import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../../core/config/app_config.dart';

enum LocationTrackingMode { offline, onlineWaiting, activeRide }

enum LocationPermissionPhase {
  unknown,
  denied,
  deniedForever,
  whileInUse,
  always,
  serviceDisabled,
}

class CaptainLocationSample {
  const CaptainLocationSample({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.heading,
    required this.speed,
    required this.timestamp,
    this.isMocked = false,
  });

  final double latitude;
  final double longitude;
  final double accuracy;
  final double heading;
  final double speed;
  final DateTime timestamp;
  final bool isMocked;

  bool get isValidCoordinate =>
      latitude.abs() <= 90 &&
      longitude.abs() <= 180 &&
      !(latitude == 0 && longitude == 0);

  bool get isStale {
    final age = DateTime.now().difference(timestamp).inSeconds;
    return age > AppConfig.staleLocationThresholdSeconds;
  }

  bool get isAccurateEnough =>
      accuracy > 0 && accuracy <= AppConfig.minAcceptableAccuracyMeters;

  CaptainLocationSample copyWith({
    double? latitude,
    double? longitude,
    double? accuracy,
    double? heading,
    double? speed,
    DateTime? timestamp,
    bool? isMocked,
  }) {
    return CaptainLocationSample(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      heading: heading ?? this.heading,
      speed: speed ?? this.speed,
      timestamp: timestamp ?? this.timestamp,
      isMocked: isMocked ?? this.isMocked,
    );
  }
}

/// Foreground GPS tracking for online waiting and (later) active rides.
/// Background tracking is prepared architecturally but not claimed complete.
abstract class LocationTrackingService {
  Future<bool> isGpsEnabled();
  Future<LocationPermissionPhase> permissionStatus();
  Future<LocationPermissionPhase> requestPermission();
  Future<bool> openLocationSettings();
  Future<bool> openAppSettings();
  Future<CaptainLocationSample?> getCurrentLocation();
  Stream<CaptainLocationSample> watchLocation({
    required LocationTrackingMode mode,
  });
  Future<void> stop();
  CaptainLocationSample? get lastKnown;
}

class GeolocatorLocationTrackingService implements LocationTrackingService {
  StreamSubscription<Position>? _subscription;
  final _controller = StreamController<CaptainLocationSample>.broadcast();
  CaptainLocationSample? _lastKnown;
  LocationTrackingMode _mode = LocationTrackingMode.offline;

  @override
  CaptainLocationSample? get lastKnown => _lastKnown;

  @override
  Future<bool> isGpsEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationPermissionPhase> permissionStatus() async {
    final service = await Geolocator.isLocationServiceEnabled();
    if (!service) return LocationPermissionPhase.serviceDisabled;

    final permission = await Geolocator.checkPermission();
    return _mapPermission(permission);
  }

  @override
  Future<LocationPermissionPhase> requestPermission() async {
    final service = await Geolocator.isLocationServiceEnabled();
    if (!service) return LocationPermissionPhase.serviceDisabled;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return _mapPermission(permission);
  }

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  @override
  Future<bool> openAppSettings() => ph.openAppSettings();

  @override
  Future<CaptainLocationSample?> getCurrentLocation() async {
    final permission = await requestPermission();
    if (permission != LocationPermissionPhase.whileInUse &&
        permission != LocationPermissionPhase.always) {
      return null;
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    final sample = _toSample(position);
    if (!sample.isValidCoordinate) return null;
    _lastKnown = sample;
    return sample;
  }

  @override
  Stream<CaptainLocationSample> watchLocation({
    required LocationTrackingMode mode,
  }) {
    _mode = mode;
    unawaited(_restartWatch());
    return _controller.stream;
  }

  Future<void> _restartWatch() async {
    await _subscription?.cancel();
    _subscription = null;
    if (_mode == LocationTrackingMode.offline) return;

    final permission = await requestPermission();
    if (permission != LocationPermissionPhase.whileInUse &&
        permission != LocationPermissionPhase.always) {
      return;
    }

    final interval = _mode == LocationTrackingMode.activeRide
        ? AppConfig.activeRideLocationIntervalSeconds
        : AppConfig.onlineLocationIntervalSeconds;

    final settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: _mode == LocationTrackingMode.activeRide ? 5 : 12,
      timeLimit: Duration(seconds: interval + 20),
    );

    _subscription = Geolocator.getPositionStream(
      locationSettings: settings,
    ).listen(
      (position) {
        final sample = _toSample(position);
        if (!sample.isValidCoordinate) return;
        _lastKnown = sample;
        if (!_controller.isClosed) {
          _controller.add(sample);
        }
      },
      onError: (Object error, StackTrace stack) {
        // Surface as stream pause; AvailabilityBloc handles GPS errors.
      },
    );
  }

  @override
  Future<void> stop() async {
    _mode = LocationTrackingMode.offline;
    await _subscription?.cancel();
    _subscription = null;
  }

  CaptainLocationSample _toSample(Position position) {
    return CaptainLocationSample(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      heading: position.heading,
      speed: position.speed,
      timestamp: position.timestamp,
      isMocked: position.isMocked,
    );
  }

  LocationPermissionPhase _mapPermission(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.denied => LocationPermissionPhase.denied,
      LocationPermission.deniedForever => LocationPermissionPhase.deniedForever,
      LocationPermission.whileInUse => LocationPermissionPhase.whileInUse,
      LocationPermission.always => LocationPermissionPhase.always,
      LocationPermission.unableToDetermine => LocationPermissionPhase.unknown,
    };
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }
}
