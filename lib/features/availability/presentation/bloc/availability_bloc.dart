import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/network_info.dart';
import '../../../../services/location/location_tracking_service.dart';
import '../../../../services/realtime/realtime_service.dart';
import '../../../auth/domain/entities/driver.dart';
import '../../../location/domain/repositories/location_repository.dart';
import '../../domain/repositories/availability_repository.dart';

part 'availability_event.dart';
part 'availability_state.dart';

class AvailabilityBloc extends Bloc<AvailabilityEvent, AvailabilityState> {
  AvailabilityBloc({
    required AvailabilityRepository availabilityRepository,
    required LocationRepository locationRepository,
    required NetworkInfo networkInfo,
    required RealtimeService realtimeService,
  })  : _availabilityRepository = availabilityRepository,
        _locationRepository = locationRepository,
        _networkInfo = networkInfo,
        _realtimeService = realtimeService,
        super(const AvailabilityState()) {
    on<AvailabilityHydrated>(_onHydrated);
    on<AvailabilityGoOnlineRequested>(_onGoOnline);
    on<AvailabilityGoOfflineRequested>(_onGoOffline);
    on<AvailabilityTick>(_onTick);
    on<AvailabilityPermissionsRechecked>(_onRecheck);
    on<AvailabilityEngagementChanged>(_onEngagementChanged);
  }

  final AvailabilityRepository _availabilityRepository;
  final LocationRepository _locationRepository;
  final NetworkInfo _networkInfo;
  final RealtimeService _realtimeService;
  Timer? _durationTimer;

  Future<void> _onHydrated(
    AvailabilityHydrated event,
    Emitter<AvailabilityState> emit,
  ) async {
    final status = await _availabilityRepository.readStatus(event.driver.id);
    final duration =
        await _availabilityRepository.readOnlineDuration(event.driver.id);
    emit(
      state.copyWith(
        driver: event.driver,
        status: status == CaptainAvailabilityStatus.online
            ? CaptainAvailabilityStatus.offline // Require explicit go-online
            : status,
        onlineDuration: duration,
        isDemoLocal: AppConfig.isDemoAuthEnabled,
        clearError: true,
      ),
    );
    if (status == CaptainAvailabilityStatus.online) {
      // Force offline after restart until captain confirms.
      await _availabilityRepository.setStatus(
        driverId: event.driver.id,
        status: CaptainAvailabilityStatus.offline,
      );
      await _locationRepository.stopTracking();
    }
  }

  Future<void> _onGoOnline(
    AvailabilityGoOnlineRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    final driver = state.driver ?? event.driver;
    if (driver == null) return;

    if (!driver.approvalStatus.canGoOnline) {
      emit(
        state.copyWith(
          status: CaptainAvailabilityStatus.error,
          errorMessage:
              'Only approved captains can go online. Complete verification first.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: CaptainAvailabilityStatus.checkingPermissions,
        driver: driver,
        clearError: true,
      ),
    );

    if (!await _networkInfo.isConnected) {
      emit(
        state.copyWith(
          status: CaptainAvailabilityStatus.error,
          errorMessage: 'No internet connection. Connect and try again.',
        ),
      );
      return;
    }

    final gpsEnabled = await _locationRepository.isGpsEnabled();
    if (!gpsEnabled) {
      emit(
        state.copyWith(
          status: CaptainAvailabilityStatus.error,
          errorMessage: 'GPS is turned off. Enable location services.',
          permission: LocationPermissionPhase.serviceDisabled,
        ),
      );
      return;
    }

    final permission = await _locationRepository.requestPermission();
    emit(state.copyWith(permission: permission));
    if (permission == LocationPermissionPhase.denied ||
        permission == LocationPermissionPhase.deniedForever ||
        permission == LocationPermissionPhase.serviceDisabled) {
      emit(
        state.copyWith(
          status: CaptainAvailabilityStatus.error,
          errorMessage: permission == LocationPermissionPhase.deniedForever
              ? 'Location permission permanently denied. Open settings to continue.'
              : 'Location permission is required to go online.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: CaptainAvailabilityStatus.connecting));

    final token = event.accessToken;
    if (token != null && token.isNotEmpty) {
      try {
        await _realtimeService.connect(accessToken: token);
      } catch (_) {
        // Demo/local availability still proceeds with MockRealtimeService.
      }
    }

    await _realtimeService.publishOnline(driverId: driver.id);
    await _availabilityRepository.setStatus(
      driverId: driver.id,
      status: CaptainAvailabilityStatus.online,
    );

    emit(
      state.copyWith(
        status: CaptainAvailabilityStatus.online,
        onlineDuration: Duration.zero,
        isDemoLocal: true,
      ),
    );
    _startDurationTimer();
  }

  Future<void> _onGoOffline(
    AvailabilityGoOfflineRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    if (state.status == CaptainAvailabilityStatus.onRide) {
      emit(
        state.copyWith(
          errorMessage:
              'Cannot go offline during an active ride. Use cancel/emergency flow.',
        ),
      );
      return;
    }

    final driver = state.driver;
    _durationTimer?.cancel();
    await _locationRepository.stopTracking();
    if (driver != null) {
      await _realtimeService.publishOffline(driverId: driver.id);
      await _availabilityRepository.setStatus(
        driverId: driver.id,
        status: CaptainAvailabilityStatus.offline,
      );
    }
    await _realtimeService.disconnect();
    emit(
      state.copyWith(
        status: CaptainAvailabilityStatus.offline,
        clearError: true,
      ),
    );
  }

  Future<void> _onTick(
    AvailabilityTick event,
    Emitter<AvailabilityState> emit,
  ) async {
    if (state.status != CaptainAvailabilityStatus.online) return;
    final driver = state.driver;
    if (driver == null) return;
    final duration =
        await _availabilityRepository.readOnlineDuration(driver.id);
    emit(state.copyWith(onlineDuration: duration));
  }

  Future<void> _onRecheck(
    AvailabilityPermissionsRechecked event,
    Emitter<AvailabilityState> emit,
  ) async {
    final permission = await _locationRepository.permissionStatus();
    final gps = await _locationRepository.isGpsEnabled();
    emit(
      state.copyWith(
        permission: gps ? permission : LocationPermissionPhase.serviceDisabled,
      ),
    );
  }

  Future<void> _onEngagementChanged(
    AvailabilityEngagementChanged event,
    Emitter<AvailabilityState> emit,
  ) async {
    final allowed = event.status == CaptainAvailabilityStatus.busy ||
        event.status == CaptainAvailabilityStatus.onRide ||
        event.status == CaptainAvailabilityStatus.online;
    if (!allowed) return;

    final driver = state.driver;
    if (driver != null) {
      await _availabilityRepository.setStatus(
        driverId: driver.id,
        status: event.status,
      );
    }
    emit(state.copyWith(status: event.status, clearError: true));
    if (event.status == CaptainAvailabilityStatus.online) {
      _startDurationTimer();
    }
  }

  void _startDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isClosed) add(const AvailabilityTick());
    });
  }

  @override
  Future<void> close() {
    _durationTimer?.cancel();
    return super.close();
  }
}
