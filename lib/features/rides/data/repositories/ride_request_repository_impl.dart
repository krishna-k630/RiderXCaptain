import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:uuid/uuid.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/geo_math.dart';
import '../../../../services/location/location_tracking_service.dart';
import '../../../../services/realtime/realtime_service.dart';
import '../../../../services/storage/local_storage_service.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../domain/entities/active_ride.dart';
import '../../domain/entities/ride_enums.dart';
import '../../domain/entities/ride_request.dart';
import '../../domain/entities/ride_status.dart';
import '../../domain/repositories/ride_request_repository.dart';

class RideRequestRepositoryImpl implements RideRequestRepository {
  RideRequestRepositoryImpl({
    required RealtimeService realtimeService,
    required LocationTrackingService locationTrackingService,
    required LocalStorageService localStorage,
  })  : _realtimeService = realtimeService,
        _locationTrackingService = locationTrackingService,
        _localStorage = localStorage;

  final RealtimeService _realtimeService;
  final LocationTrackingService _locationTrackingService;
  final LocalStorageService _localStorage;
  final _uuid = const Uuid();
  final _signalsController =
      StreamController<RideRequestSignal>.broadcast();
  final _seenRequestIds = <String>{};
  final _pending = <String, RideRequest>{};
  final _rng = math.Random();

  StreamSubscription<Map<String, dynamic>>? _realtimeSub;
  Timer? _demoTimer;
  Timer? _firstDemoTimer;
  String? _driverId;
  VehicleCategory? _vehicleCategory;
  ActiveRide? _activeRide;
  bool _listening = false;

  /// Demo race-condition ride id — accept once to simulate conflict.
  static const demoConflictRideId = 'ride_demo_conflict';

  @override
  Stream<RideRequestSignal> get signals => _signalsController.stream;

  @override
  Future<void> startListening({
    required String driverId,
    VehicleCategory? vehicleCategory,
  }) async {
    _driverId = driverId;
    _vehicleCategory = vehicleCategory;
    if (_listening) return;
    _listening = true;

    await _realtimeService.subscribeRideRequests();
    _realtimeSub = _realtimeService.rideRequestPayloads.listen(_onRemotePayload);

    if (AppConfig.isDemoAuthEnabled) {
      _firstDemoTimer?.cancel();
      _demoTimer?.cancel();
      _firstDemoTimer = Timer(
        const Duration(seconds: 8),
        () => unawaited(_emitDemoRequest()),
      );
      _demoTimer = Timer.periodic(
        const Duration(seconds: 55),
        (_) => unawaited(_emitDemoRequest()),
      );
    }
  }

  @override
  Future<void> stopListening() async {
    _listening = false;
    _firstDemoTimer?.cancel();
    _demoTimer?.cancel();
    await _realtimeSub?.cancel();
    _realtimeSub = null;
    await _realtimeService.unsubscribeRideRequests();
    _pending.clear();
  }

  void _onRemotePayload(Map<String, dynamic> payload) {
    try {
      final type = payload['type'] as String? ?? 'incoming';
      final rideId = payload['rideId'] as String? ??
          (payload['request'] as Map?)?['id'] as String? ??
          '';
      if (rideId.isEmpty) return;

      if (type == 'incoming') {
        final request = RideRequest.fromJson(
          Map<String, dynamic>.from(payload['request'] as Map),
        );
        _pushIncoming(request);
        return;
      }

      _pending.remove(rideId);
      final signalType = switch (type) {
        'cancelled' => RideRequestSignalType.cancelledByCustomer,
        'withdrawn' => RideRequestSignalType.withdrawn,
        'assigned_to_other' => RideRequestSignalType.assignedToOther,
        _ => RideRequestSignalType.withdrawn,
      };
      _signalsController.add(
        RideRequestSignal(
          type: signalType,
          rideId: rideId,
          message: payload['message'] as String?,
        ),
      );
    } catch (_) {
      // Ignore malformed realtime payloads.
    }
  }

  Future<void> _emitDemoRequest() async {
    if (!_listening || _activeRide != null) return;
    final sample = _locationTrackingService.lastKnown;
    if (sample == null || !sample.isValidCoordinate) return;

    final origin = GeoPoint(
      latitude: sample.latitude,
      longitude: sample.longitude,
    );
    final bearing = _rng.nextDouble() * 2 * math.pi;
    final pickupDistance = 400 + _rng.nextDouble() * 900;
    final pickup = _offset(origin, pickupDistance, bearing);
    final dropBearing = bearing + (0.4 + _rng.nextDouble());
    final dropDistance = 1800 + _rng.nextDouble() * 4200;
    final destination = _offset(pickup, dropDistance, dropBearing);

    final tripMeters = GeoMath.distanceMeters(pickup, destination) * 1.2;
    final toPickup = GeoMath.distanceMeters(origin, pickup);
    final now = DateTime.now().toUtc();
    final category = RideVehicleCategoryX.fromCaptain(_vehicleCategory);
    final earnings = 45 + _rng.nextInt(120).toDouble();
    final fare = earnings + 18 + _rng.nextInt(40);

    final request = RideRequest(
      id: 'ride_${_uuid.v4().substring(0, 8)}',
      customer: RideCustomerPreview(
        id: 'cust_${_uuid.v4().substring(0, 6)}',
        name: _demoNames[_rng.nextInt(_demoNames.length)],
        rating: 4.2 + _rng.nextDouble() * 0.7,
      ),
      pickupAddress: _demoAddresses[_rng.nextInt(_demoAddresses.length)],
      pickup: pickup,
      destinationAddress:
          _demoDestinations[_rng.nextInt(_demoDestinations.length)],
      destination: destination,
      vehicleCategory: category,
      distanceToPickupMeters: toPickup,
      estimatedTripDistanceMeters: tripMeters,
      estimatedTripDuration: GeoMath.estimateDuration(tripMeters),
      estimatedCaptainEarningsInr: earnings,
      estimatedTotalFareInr: fare,
      paymentMethod: RidePaymentMethod
          .values[_rng.nextInt(RidePaymentMethod.values.length)],
      createdAt: now,
      expiresAt: now.add(AppConfig.rideRequestTimeout),
      status: RideStatus.requested,
    );

    _pushIncoming(request);
  }

  void _pushIncoming(RideRequest request) {
    if (_seenRequestIds.contains(request.id)) return;
    if (request.isExpired) return;
    if (_activeRide != null) return;
    _seenRequestIds.add(request.id);
    _pending[request.id] = request;
    _signalsController.add(
      RideRequestSignal(
        type: RideRequestSignalType.incoming,
        rideId: request.id,
        request: request,
      ),
    );
  }

  @override
  ResultFuture<ActiveRide> accept({
    required String rideId,
    required String driverId,
  }) async {
    final pending = _pending[rideId];
    if (pending == null) {
      return const Error(RideUnavailableFailure());
    }
    if (pending.isExpired) {
      _pending.remove(rideId);
      return const Error(RideExpiredFailure());
    }
    if (_activeRide != null) {
      return const Error(
        RideConflictFailure('You already have an active ride.'),
      );
    }

    // Simulate network + atomic assignment.
    await Future<void>.delayed(const Duration(milliseconds: 650));

    if (rideId == demoConflictRideId || _rng.nextDouble() < 0.04) {
      _pending.remove(rideId);
      return const Error(RideConflictFailure());
    }

    final still = _pending.remove(rideId);
    if (still == null || still.isExpired) {
      return const Error(RideExpiredFailure());
    }

    final active = ActiveRide.fromRequest(
      request: still.copyWith(status: RideStatus.accepted),
      customerPhone: _demoPhones[_rng.nextInt(_demoPhones.length)],
      status: RideStatus.enRouteToPickup,
    );
    _activeRide = active;
    await _localStorage.setString(
      StorageKeys.activeRideId,
      active.id,
    );
    await _localStorage.setString(
      _activeRideStorageKey(driverId),
      jsonEncode(active.toJson()),
    );
    return Success(active);
  }

  @override
  ResultFuture<void> decline({
    required String rideId,
    required String driverId,
  }) async {
    _pending.remove(rideId);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return const Success(null);
  }

  @override
  ResultFuture<ActiveRide> markArrivedAtPickup({required String rideId}) async {
    final active = _activeRide;
    if (active == null || active.id != rideId) {
      return const Error(RideUnavailableFailure('No active ride to update.'));
    }
    if (!RideStateMachine.canTransition(
      active.status,
      RideStatus.arrivedAtPickup,
    )) {
      return Error(
        ValidationFailure(
          'Cannot mark arrived from ${active.status.name}.',
        ),
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final updated = active.copyWith(status: RideStatus.arrivedAtPickup);
    _activeRide = updated;
    final driverId = _driverId;
    if (driverId != null) {
      await _localStorage.setString(
        _activeRideStorageKey(driverId),
        jsonEncode(updated.toJson()),
      );
    }
    return Success(updated);
  }

  @override
  ResultFuture<void> cancelAssigned({
    required String rideId,
    required String reason,
  }) async {
    final active = _activeRide;
    if (active == null || active.id != rideId) {
      return const Error(RideUnavailableFailure());
    }
    if (!RideStateMachine.canTransition(active.status, RideStatus.cancelled)) {
      return const Error(ValidationFailure('Ride cannot be cancelled now.'));
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _activeRide = null;
    await clearActiveRide();
    return const Success(null);
  }

  @override
  ResultFuture<ActiveRide?> restoreActiveRide() async {
    final driverId = _driverId;
    if (driverId == null) return const Success(null);
    final raw = await _localStorage.getString(_activeRideStorageKey(driverId));
    if (raw == null || raw.isEmpty) return const Success(null);
    try {
      final active = ActiveRide.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
      if (!active.status.isActiveAssignment) {
        await clearActiveRide();
        return const Success(null);
      }
      _activeRide = active;
      return Success(active);
    } catch (_) {
      await clearActiveRide();
      return const Success(null);
    }
  }

  @override
  Future<void> clearActiveRide() async {
    _activeRide = null;
    await _localStorage.remove(StorageKeys.activeRideId);
    final driverId = _driverId;
    if (driverId != null) {
      await _localStorage.remove(_activeRideStorageKey(driverId));
    }
  }

  String _activeRideStorageKey(String driverId) =>
      'active_ride_payload_$driverId';

  GeoPoint _offset(GeoPoint origin, double meters, double bearingRad) {
    const earth = 6371000.0;
    final lat1 = origin.latitude * math.pi / 180;
    final lng1 = origin.longitude * math.pi / 180;
    final ang = meters / earth;
    final lat2 = math.asin(
      math.sin(lat1) * math.cos(ang) +
          math.cos(lat1) * math.sin(ang) * math.cos(bearingRad),
    );
    final lng2 = lng1 +
        math.atan2(
          math.sin(bearingRad) * math.sin(ang) * math.cos(lat1),
          math.cos(ang) - math.sin(lat1) * math.sin(lat2),
        );
    return GeoPoint(
      latitude: lat2 * 180 / math.pi,
      longitude: lng2 * 180 / math.pi,
    );
  }

  static const _demoNames = [
    'Aarav Sharma',
    'Priya Nair',
    'Rohan Mehta',
    'Ananya Iyer',
    'Vikram Patel',
  ];

  static const _demoAddresses = [
    '12 MG Road, near Metro Gate 2',
    'Indiranagar 100 Feet Rd',
    'Koramangala 5th Block',
    'HSR Layout Sector 2',
    'Jayanagar 4th Block',
  ];

  static const _demoDestinations = [
    'Kempegowda International Airport',
    'UB City Mall',
    'Manyata Tech Park',
    'Electronic City Phase 1',
    'Whitefield ITPL Main Gate',
  ];

  static const _demoPhones = [
    '+919811122233',
    '+919900112233',
    '+918888777666',
  ];
}
