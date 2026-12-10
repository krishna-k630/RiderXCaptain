import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/geo_math.dart';
import '../../../../services/location/location_tracking_service.dart';
import '../../../../services/realtime/delivery_location_tracker.dart';
import '../../../../services/realtime/realtime_service.dart';
import '../../domain/entities/active_ride.dart';
import '../../domain/entities/ride_enums.dart';
import '../../domain/entities/ride_status.dart';
import '../../domain/entities/route_info.dart';
import '../../domain/repositories/ride_request_repository.dart';
import '../../domain/repositories/route_repository.dart';

part 'active_ride_event.dart';
part 'active_ride_state.dart';

class ActiveRideBloc extends Bloc<ActiveRideEvent, ActiveRideState> {
  ActiveRideBloc({
    required RideRequestRepository rideRequestRepository,
    required RouteRepository routeRepository,
    required LocationTrackingService locationTrackingService,
    required DeliveryLocationTracker deliveryLocationTracker,
    this.driverId,
    this.accessToken,
  })  : _rideRequestRepository = rideRequestRepository,
        _routeRepository = routeRepository,
        _locationTrackingService = locationTrackingService,
        _deliveryLocationTracker = deliveryLocationTracker,
        super(const ActiveRideState()) {
    on<ActiveRideAssigned>(_onAssigned);
    on<ActiveRideRestoreRequested>(_onRestore);
    on<ActiveRideRouteRefreshRequested>(_onRouteRefresh);
    on<ActiveRideArrivedPressed>(_onArrived);
    on<ActiveRideCancelPressed>(_onCancel);
    on<ActiveRideCleared>(_onCleared);
  }

  final RideRequestRepository _rideRequestRepository;
  final RouteRepository _routeRepository;
  final LocationTrackingService _locationTrackingService;
  final DeliveryLocationTracker _deliveryLocationTracker;
  final String? driverId;
  final String? accessToken;
  GeoPoint? _lastRouteOrigin;

  Future<void> _onAssigned(
    ActiveRideAssigned event,
    Emitter<ActiveRideState> emit,
  ) async {
    emit(
      state.copyWith(
        ride: event.ride,
        clearError: true,
        clearRoute: true,
      ),
    );
    await _startDeliveryTracking(event.ride);
    await _refreshRoute(emit, force: true);
  }

  Future<void> _startDeliveryTracking(ActiveRide ride) async {
    final ids = resolveDeliverySocketIds(
      rideId: ride.id,
      driverId: driverId ?? 'unknown',
    );
    await _deliveryLocationTracker.start(
      orderId: ids.orderId,
      deliveryPartnerId: ids.deliveryPartnerId,
      accessToken: accessToken,
    );
  }

  Future<void> _onRestore(
    ActiveRideRestoreRequested event,
    Emitter<ActiveRideState> emit,
  ) async {
    final result = await _rideRequestRepository.restoreActiveRide();
    await result.fold(
      (failure) async {
        emit(state.copyWith(errorMessage: failure.message));
      },
      (ride) async {
        if (ride == null) {
          emit(const ActiveRideState());
          return;
        }
        emit(state.copyWith(ride: ride, clearError: true));
        await _startDeliveryTracking(ride);
        await _refreshRoute(emit, force: true);
      },
    );
  }

  Future<void> _onRouteRefresh(
    ActiveRideRouteRefreshRequested event,
    Emitter<ActiveRideState> emit,
  ) async {
    await _refreshRoute(emit, force: event.force);
  }

  Future<void> _refreshRoute(
    Emitter<ActiveRideState> emit, {
    required bool force,
  }) async {
    final ride = state.ride;
    if (ride == null) return;
    final sample = _locationTrackingService.lastKnown;
    if (sample == null || !sample.isValidCoordinate) {
      emit(state.copyWith(routeUnavailable: true));
      return;
    }
    final origin = GeoPoint(
      latitude: sample.latitude,
      longitude: sample.longitude,
    );

    // Avoid Routes calls on every GPS tick.
    if (!force &&
        _lastRouteOrigin != null &&
        GeoMath.distanceMeters(_lastRouteOrigin!, origin) < 45) {
      return;
    }

    emit(state.copyWith(isRouteLoading: true, clearError: true));
    final result = await _routeRepository.computeRoute(
      origin: origin,
      destination: ride.pickup,
    );
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            isRouteLoading: false,
            routeUnavailable: true,
            errorMessage: failure.message,
          ),
        );
      },
      (route) {
        _lastRouteOrigin = origin;
        emit(
          state.copyWith(
            isRouteLoading: false,
            route: route,
            routeUnavailable: false,
            remainingDistanceMeters: route.distanceMeters,
            remainingDuration: route.duration,
          ),
        );
      },
    );
  }

  Future<void> _onArrived(
    ActiveRideArrivedPressed event,
    Emitter<ActiveRideState> emit,
  ) async {
    final ride = state.ride;
    if (ride == null || state.isUpdating) return;
    if (!RideStateMachine.canTransition(
      ride.status,
      RideStatus.arrivedAtPickup,
    )) {
      emit(
        state.copyWith(
          errorMessage: 'Cannot mark arrived from ${ride.status.label}.',
        ),
      );
      return;
    }

    emit(state.copyWith(isUpdating: true, clearError: true));
    final result =
        await _rideRequestRepository.markArrivedAtPickup(rideId: ride.id);
    result.fold(
      (failure) {
        emit(
          state.copyWith(isUpdating: false, errorMessage: failure.message),
        );
      },
      (updated) {
        // Keep emitting delivery:location after arrival (through trip stages).
        emit(
          state.copyWith(
            isUpdating: false,
            ride: updated,
            arrivedConfirmed: true,
          ),
        );
      },
    );
  }

  Future<void> _onCancel(
    ActiveRideCancelPressed event,
    Emitter<ActiveRideState> emit,
  ) async {
    final ride = state.ride;
    if (ride == null || state.isUpdating) return;
    emit(state.copyWith(isUpdating: true, clearError: true));
    final result = await _rideRequestRepository.cancelAssigned(
      rideId: ride.id,
      reason: event.reason,
    );
    await result.fold(
      (failure) async {
        emit(
          state.copyWith(isUpdating: false, errorMessage: failure.message),
        );
      },
      (_) async {
        await _deliveryLocationTracker.stop();
        _lastRouteOrigin = null;
        emit(const ActiveRideState(cancelCompleted: true));
      },
    );
  }

  Future<void> _onCleared(
    ActiveRideCleared event,
    Emitter<ActiveRideState> emit,
  ) async {
    await _deliveryLocationTracker.stop();
    _lastRouteOrigin = null;
    emit(const ActiveRideState());
  }
}
