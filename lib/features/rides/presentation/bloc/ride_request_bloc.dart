import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/failures.dart';
import '../../../../services/location/location_tracking_service.dart';
import '../../../../services/rides/ride_alert_service.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../domain/entities/active_ride.dart';
import '../../domain/entities/ride_enums.dart';
import '../../domain/entities/ride_request.dart';
import '../../domain/entities/ride_status.dart';
import '../../domain/entities/route_info.dart';
import '../../domain/repositories/ride_request_repository.dart';
import '../../domain/repositories/route_repository.dart';

part 'ride_request_event.dart';
part 'ride_request_state.dart';

class RideRequestBloc extends Bloc<RideRequestEvent, RideRequestState> {
  RideRequestBloc({
    required RideRequestRepository rideRequestRepository,
    required RouteRepository routeRepository,
    required LocationTrackingService locationTrackingService,
    required RideAlertService rideAlertService,
  })  : _rideRequestRepository = rideRequestRepository,
        _routeRepository = routeRepository,
        _locationTrackingService = locationTrackingService,
        _rideAlertService = rideAlertService,
        super(const RideRequestState()) {
    on<RideRequestListeningStarted>(_onListeningStarted);
    on<RideRequestListeningStopped>(_onListeningStopped);
    on<RideRequestSignalReceived>(_onSignal);
    on<RideRequestTick>(_onTick);
    on<RideRequestAcceptPressed>(_onAccept);
    on<RideRequestDeclinePressed>(_onDecline);
    on<RideRequestDismissed>(_onDismissed);
    on<RideRequestEligibilityUpdated>(_onEligibilityUpdated);
  }

  final RideRequestRepository _rideRequestRepository;
  final RouteRepository _routeRepository;
  final LocationTrackingService _locationTrackingService;
  final RideAlertService _rideAlertService;

  StreamSubscription<RideRequestSignal>? _signalSub;
  Timer? _ticker;
  final _queue = <RideRequest>[];

  Future<void> _onListeningStarted(
    RideRequestListeningStarted event,
    Emitter<RideRequestState> emit,
  ) async {
    emit(
      state.copyWith(
        driverId: event.driverId,
        vehicleCategory: event.vehicleCategory,
        eligibility: event.eligibility,
        clearError: true,
      ),
    );
    await _signalSub?.cancel();
    await _rideRequestRepository.startListening(
      driverId: event.driverId,
      vehicleCategory: event.vehicleCategory,
    );
    _signalSub = _rideRequestRepository.signals.listen((signal) {
      if (!isClosed) add(RideRequestSignalReceived(signal));
    });
  }

  Future<void> _onListeningStopped(
    RideRequestListeningStopped event,
    Emitter<RideRequestState> emit,
  ) async {
    _ticker?.cancel();
    await _signalSub?.cancel();
    _signalSub = null;
    await _rideRequestRepository.stopListening();
    await _rideAlertService.stop();
    _queue.clear();
    emit(const RideRequestState());
  }

  void _onEligibilityUpdated(
    RideRequestEligibilityUpdated event,
    Emitter<RideRequestState> emit,
  ) {
    emit(state.copyWith(eligibility: event.eligibility));
    if (!event.eligibility.canReceiveRequests && state.hasIncoming) {
      add(const RideRequestDismissed(reason: 'Not eligible'));
    }
  }

  Future<void> _onSignal(
    RideRequestSignalReceived event,
    Emitter<RideRequestState> emit,
  ) async {
    final signal = event.signal;

    if (signal.type != RideRequestSignalType.incoming) {
      if (state.current?.id == signal.rideId) {
        await _stopPresentation();
        emit(
          state.copyWith(
            clearCurrent: true,
            clearRoute: true,
            statusMessage: signal.message ?? _messageFor(signal.type),
            phase: RideRequestPhase.idle,
          ),
        );
        _showNext(emit);
      } else {
        _queue.removeWhere((r) => r.id == signal.rideId);
      }
      return;
    }

    final request = signal.request;
    if (request == null) return;
    if (!_isEligible(request)) return;
    if (state.current?.id == request.id) return;
    if (_queue.any((r) => r.id == request.id)) return;

    if (state.hasIncoming) {
      _queue.add(request);
      return;
    }

    await _present(request, emit);
  }

  Future<void> _present(
    RideRequest request,
    Emitter<RideRequestState> emit,
  ) async {
    emit(
      state.copyWith(
        current: request,
        phase: RideRequestPhase.presenting,
        clearError: true,
        clearRoute: true,
        clearStatusMessage: true,
      ),
    );
    await _rideAlertService.startIncomingAlert();
    _startTicker();

    final origin = _captainPoint() ?? request.pickup;
    final routeResult = await _routeRepository.computeRoute(
      origin: origin,
      destination: request.pickup,
    );
    // Also preview trip pickup → destination when available.
    final tripResult = await _routeRepository.computeRoute(
      origin: request.pickup,
      destination: request.destination,
      intermediates: request.stops.map((s) => s.location).toList(),
    );

    if (state.current?.id != request.id) return;

    RouteInfo? preview;
    routeResult.fold((_) {}, (r) => preview = r);
    RouteInfo? trip;
    tripResult.fold((_) {}, (r) => trip = r);

    emit(
      state.copyWith(
        pickupRoute: preview,
        tripRoute: trip,
        routeUnavailable: preview == null,
      ),
    );
  }

  Future<void> _onTick(
    RideRequestTick event,
    Emitter<RideRequestState> emit,
  ) async {
    final current = state.current;
    if (current == null) return;
    if (state.phase == RideRequestPhase.accepting) return;

    final remaining = current.remainingTime();
    emit(state.copyWith(remaining: remaining));

    if (remaining == Duration.zero || current.isExpired) {
      await _stopPresentation();
      emit(
        state.copyWith(
          clearCurrent: true,
          clearRoute: true,
          phase: RideRequestPhase.idle,
          statusMessage: 'Ride request expired',
        ),
      );
      _showNext(emit);
      return;
    }

    // Soft pulse every 4 seconds while presenting.
    if (remaining.inSeconds % 4 == 0) {
      await _rideAlertService.pulse();
    }
  }

  Future<void> _onAccept(
    RideRequestAcceptPressed event,
    Emitter<RideRequestState> emit,
  ) async {
    final current = state.current;
    final driverId = state.driverId;
    if (current == null || driverId == null) return;
    if (state.phase == RideRequestPhase.accepting) return;
    if (!state.eligibility.canReceiveRequests) {
      emit(
        state.copyWith(
          errorMessage: 'You are not eligible to accept rides right now.',
        ),
      );
      return;
    }
    if (current.isExpired) {
      emit(state.copyWith(errorMessage: 'This request has expired.'));
      await _expireCurrent(emit);
      return;
    }

    emit(
      state.copyWith(
        phase: RideRequestPhase.accepting,
        current: current.copyWith(status: RideStatus.accepting),
        clearError: true,
      ),
    );
    await _rideAlertService.stop();

    final result = await _rideRequestRepository.accept(
      rideId: current.id,
      driverId: driverId,
    );

    await result.fold(
      (failure) async {
        await _stopPresentation();
        final message = failure.message;
        final conflict = failure is RideConflictFailure;
        emit(
          state.copyWith(
            clearCurrent: true,
            clearRoute: true,
            phase: RideRequestPhase.idle,
            errorMessage: message,
            statusMessage: conflict
                ? 'Another captain accepted this ride'
                : message,
          ),
        );
        _showNext(emit);
      },
      (activeRide) async {
        _ticker?.cancel();
        _queue.clear();
        emit(
          state.copyWith(
            phase: RideRequestPhase.assigned,
            assignedRide: activeRide,
            clearCurrent: true,
            clearRoute: true,
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> _onDecline(
    RideRequestDeclinePressed event,
    Emitter<RideRequestState> emit,
  ) async {
    final current = state.current;
    final driverId = state.driverId;
    if (current == null || driverId == null) return;
    if (state.phase == RideRequestPhase.accepting) return;

    await _rideRequestRepository.decline(
      rideId: current.id,
      driverId: driverId,
    );
    await _stopPresentation();
    emit(
      state.copyWith(
        clearCurrent: true,
        clearRoute: true,
        phase: RideRequestPhase.idle,
        statusMessage: 'Ride declined',
      ),
    );
    _showNext(emit);
  }

  Future<void> _onDismissed(
    RideRequestDismissed event,
    Emitter<RideRequestState> emit,
  ) async {
    await _stopPresentation();
    emit(
      state.copyWith(
        clearCurrent: true,
        clearRoute: true,
        phase: RideRequestPhase.idle,
        statusMessage: event.reason,
        clearAssigned: true,
      ),
    );
  }

  Future<void> _expireCurrent(Emitter<RideRequestState> emit) async {
    await _stopPresentation();
    emit(
      state.copyWith(
        clearCurrent: true,
        clearRoute: true,
        phase: RideRequestPhase.idle,
        statusMessage: 'Ride request expired',
      ),
    );
    _showNext(emit);
  }

  void _showNext(Emitter<RideRequestState> emit) {
    if (_queue.isEmpty) return;
    final next = _queue.removeAt(0);
    if (!_isEligible(next) || next.isExpired) {
      _showNext(emit);
      return;
    }
    unawaited(_present(next, emit));
  }

  bool _isEligible(RideRequest request) {
    final eligibility = state.eligibility;
    if (!eligibility.canReceiveRequests) return false;
    if (!request.vehicleCategory.matchesCaptain(state.vehicleCategory)) {
      return false;
    }
    return true;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isClosed) add(const RideRequestTick());
    });
  }

  Future<void> _stopPresentation() async {
    _ticker?.cancel();
    await _rideAlertService.stop();
  }

  String _messageFor(RideRequestSignalType type) => switch (type) {
        RideRequestSignalType.cancelledByCustomer =>
          'Customer cancelled the request',
        RideRequestSignalType.withdrawn => 'Request withdrawn',
        RideRequestSignalType.assignedToOther =>
          'Ride assigned to another captain',
        RideRequestSignalType.incoming => '',
      };

  GeoPoint? _captainPoint() {
    final sample = _locationTrackingService.lastKnown;
    if (sample == null || !sample.isValidCoordinate) return null;
    return GeoPoint(latitude: sample.latitude, longitude: sample.longitude);
  }

  @override
  Future<void> close() async {
    _ticker?.cancel();
    await _signalSub?.cancel();
    await _rideAlertService.stop();
    return super.close();
  }
}
