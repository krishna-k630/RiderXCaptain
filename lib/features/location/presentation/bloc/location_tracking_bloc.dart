import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/location/location_tracking_service.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../domain/repositories/location_repository.dart';

part 'location_tracking_event.dart';
part 'location_tracking_state.dart';

class LocationTrackingBloc
    extends Bloc<LocationTrackingEvent, LocationTrackingState> {
  LocationTrackingBloc({
    required LocationRepository locationRepository,
  })  : _locationRepository = locationRepository,
        super(const LocationTrackingState()) {
    on<LocationTrackingStarted>(_onStarted);
    on<LocationTrackingStopped>(_onStopped);
    on<LocationRefreshRequested>(_onRefresh);
    on<_LocationSampleReceived>(_onSample);
    on<LocationAddressRequested>(_onAddress);
  }

  final LocationRepository _locationRepository;
  StreamSubscription<CaptainLocationSample>? _sub;
  Timer? _addressDebounce;

  Future<void> _onStarted(
    LocationTrackingStarted event,
    Emitter<LocationTrackingState> emit,
  ) async {
    emit(
      state.copyWith(
        mode: event.mode,
        driverId: event.driverId,
        vehicleCategory: event.vehicleCategory,
        isTracking: true,
        clearError: true,
      ),
    );
    await _sub?.cancel();
    _sub = _locationRepository.watch(mode: event.mode).listen((sample) {
      if (!isClosed) add(_LocationSampleReceived(sample));
    });

    final current = await _locationRepository.currentLocation();
    current.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (sample) => add(_LocationSampleReceived(sample)),
    );
  }

  Future<void> _onStopped(
    LocationTrackingStopped event,
    Emitter<LocationTrackingState> emit,
  ) async {
    await _sub?.cancel();
    _sub = null;
    _addressDebounce?.cancel();
    await _locationRepository.stopTracking();
    emit(state.copyWith(isTracking: false, mode: LocationTrackingMode.offline));
  }

  Future<void> _onRefresh(
    LocationRefreshRequested event,
    Emitter<LocationTrackingState> emit,
  ) async {
    final result = await _locationRepository.currentLocation();
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (sample) => add(_LocationSampleReceived(sample)),
    );
  }

  Future<void> _onSample(
    _LocationSampleReceived event,
    Emitter<LocationTrackingState> emit,
  ) async {
    final sample = event.sample;
    emit(
      state.copyWith(
        sample: sample,
        clearError: true,
      ),
    );

    // Do not emit socket `delivery:location` here.
    // Online-waiting GPS is local/map-only. Active-ride socket emits are owned
    // by DeliveryLocationTracker (fixed 4s cadence after accept).

    _addressDebounce?.cancel();
    _addressDebounce = Timer(const Duration(milliseconds: 700), () {
      if (!isClosed) {
        add(
          LocationAddressRequested(
            latitude: sample.latitude,
            longitude: sample.longitude,
          ),
        );
      }
    });
  }

  Future<void> _onAddress(
    LocationAddressRequested event,
    Emitter<LocationTrackingState> emit,
  ) async {
    final result = await _locationRepository.reverseGeocode(
      latitude: event.latitude,
      longitude: event.longitude,
    );
    result.fold(
      (failure) {
        // Keep last readable address; show coordinate hint only if empty.
        if (state.address == null || state.address!.isEmpty) {
          emit(
            state.copyWith(
              address:
                  'Lat ${event.latitude.toStringAsFixed(5)}, Lng ${event.longitude.toStringAsFixed(5)}',
              addressWarning: failure.message,
            ),
          );
        }
      },
      (resolved) => emit(
        state.copyWith(
          address: resolved.formatted,
          addressWarning: resolved.isPlusCodeOnly
              ? 'Readable street address unavailable for this spot'
              : null,
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    _addressDebounce?.cancel();
    await _sub?.cancel();
    await _locationRepository.stopTracking();
    return super.close();
  }
}
