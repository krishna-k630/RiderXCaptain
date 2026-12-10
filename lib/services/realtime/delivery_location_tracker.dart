import 'dart:async';
import 'dart:math' as math;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import '../location/location_tracking_service.dart';
import 'delivery_location_payload.dart';
import 'realtime_service.dart';

/// Publishes the captain's live GPS as `delivery:location` while an accepted
/// ride is active.
///
/// * Owns a high-accuracy GPS stream for the whole ride (independent of which
///   screen is open) and releases it when the ride ends.
/// * Publishes each new valid fix: about every second while moving, every
///   five seconds while stationary. Never a cached or repeated fix.
/// * Drops invalid, inaccurate, mocked (production), out-of-order and
///   physically impossible fixes.
/// * Adds a per-ride sequence number so customers can drop duplicates and
///   late events.
/// * Does not queue while offline; on reconnect it publishes the latest
///   valid fix immediately.
class DeliveryLocationTracker {
  DeliveryLocationTracker({
    required RealtimeService realtimeService,
    required LocationTrackingService locationTrackingService,
    Connectivity? connectivity,
    DateTime Function()? clock,
  })  : _realtime = realtimeService,
        _location = locationTrackingService,
        _connectivity = connectivity ?? Connectivity(),
        _clock = clock ?? DateTime.now;

  final RealtimeService _realtime;
  final LocationTrackingService _location;
  final Connectivity _connectivity;
  final DateTime Function() _clock;

  StreamSubscription<CaptainLocationSample>? _gpsSub;
  StreamSubscription<RealtimeConnectionStatus>? _statusSub;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  String? _orderId;
  String? _deliveryPartnerId;
  String? _accessToken;
  bool _running = false;

  CaptainLocationSample? _latest;
  CaptainLocationSample? _lastPublished;
  CaptainLocationSample? _jumpCandidate;
  DateTime? _lastPublishAt;
  double _lastValidHeading = 0;
  int _sequence = 0;
  bool _publishing = false;

  bool get isActive => _running;
  String? get activeOrderId => _orderId;
  int get sequence => _sequence;

  Future<void> start({
    required String orderId,
    required String deliveryPartnerId,
    String? accessToken,
  }) async {
    // Restart cleanly for a new accepted ride (no duplicate subscriptions).
    await stop(disconnectSocket: false);

    _orderId = orderId;
    _deliveryPartnerId = deliveryPartnerId;
    _accessToken = accessToken;
    _running = true;
    _sequence = 0;

    await _ensureConnectivityListener();
    _statusSub = _realtime.connectionStatus.listen(_onStatus);
    try {
      await _realtime.connect(accessToken: accessToken ?? '');
    } catch (_) {
      // Socket.IO keeps reconnecting; the status listener publishes on connect.
    }

    await _location.holdActiveRideTracking(true);
    _gpsSub = _location
        .watchLocation(mode: LocationTrackingMode.activeRide)
        .listen(_onFix);

    // Show the captain immediately: a fresh last fix, otherwise one
    // high-accuracy fix. Never a stale cached position.
    var seed = _location.lastKnown;
    if (seed == null || _ageSeconds(seed) > 10) {
      try {
        seed = await _location.getCurrentLocation();
      } catch (_) {
        seed = null;
      }
    }
    if (seed != null && _running) _onFix(seed, force: true);
  }

  Future<void> stop({bool disconnectSocket = true}) async {
    final bool wasRunning = _running;
    _running = false;
    await _gpsSub?.cancel();
    _gpsSub = null;
    await _statusSub?.cancel();
    _statusSub = null;
    await _connectivitySub?.cancel();
    _connectivitySub = null;
    _orderId = null;
    _deliveryPartnerId = null;
    _accessToken = null;
    _latest = null;
    _lastPublished = null;
    _jumpCandidate = null;
    _lastPublishAt = null;
    if (wasRunning) {
      // Ride ended: drop back to the screen-driven mode (stops the
      // high-accuracy stream and the foreground service).
      await _location.holdActiveRideTracking(false);
    }
    if (disconnectSocket) {
      await _realtime.disconnect();
    }
  }

  Future<void> _ensureConnectivityListener() async {
    await _connectivitySub?.cancel();
    try {
      _connectivitySub = _connectivity.onConnectivityChanged.listen((results) {
        final online = results.any((r) => r != ConnectivityResult.none);
        if (online && _running) {
          unawaited(resumeIfNeeded(accessToken: _accessToken));
        }
      });
    } catch (_) {
      // Platform channels may be unavailable in unit tests.
      _connectivitySub = null;
    }
  }

  /// After connectivity returns. Lets an in-progress Socket.IO reconnect
  /// finish instead of tearing the socket down.
  Future<void> resumeIfNeeded({String? accessToken}) async {
    if (!_running) return;
    final status = _realtime.currentStatus;
    if (status == RealtimeConnectionStatus.connected) {
      await _publishLatest(reason: 'online');
      return;
    }
    if (status == RealtimeConnectionStatus.connecting ||
        status == RealtimeConnectionStatus.reconnecting) {
      return;
    }
    try {
      await _realtime.connect(accessToken: accessToken ?? _accessToken ?? '');
    } catch (_) {
      return;
    }
  }

  void _onStatus(RealtimeConnectionStatus status) {
    if (!_running) return;
    if (status == RealtimeConnectionStatus.connected) {
      // Restore the latest valid location right after (re)connect.
      unawaited(_publishLatest(reason: 'reconnected'));
    }
  }

  /// Validates a GPS fix and publishes it when due.
  void _onFix(CaptainLocationSample fix, {bool force = false}) {
    if (!_running) return;
    final String? rejection = _reject(fix);
    if (rejection != null) {
      _debug('drop reason=$rejection acc=${fix.accuracy.toStringAsFixed(1)}');
      return;
    }
    if (_validHeading(fix)) _lastValidHeading = fix.heading;
    _latest = fix;
    _jumpCandidate = null;
    if (force || _publishDue(fix)) {
      unawaited(_publishLatest(reason: force ? 'start' : 'gps'));
    }
  }

  String? _reject(CaptainLocationSample fix) {
    if (!fix.isValidCoordinate ||
        !fix.latitude.isFinite ||
        !fix.longitude.isFinite) {
      return 'invalid';
    }
    if (fix.isMocked && AppConfig.isProduction) return 'mocked';
    if (fix.accuracy <= 0 || fix.accuracy > AppConfig.publishMaxAccuracyMeters) {
      return 'inaccurate';
    }
    final last = _latest;
    if (last == null) return null;
    final int dtMs = fix.timestamp.difference(last.timestamp).inMilliseconds;
    if (dtMs <= 0) return 'not-newer';
    final double meters = _meters(last, fix);
    final double slack = 100 + last.accuracy + fix.accuracy;
    if (meters > slack &&
        meters / (dtMs / 1000) > AppConfig.maxPlausibleSpeedMps) {
      // Accept a relocation only when a second fix confirms it.
      final candidate = _jumpCandidate;
      if (candidate != null) {
        final int cDt = fix.timestamp.difference(candidate.timestamp).inMilliseconds;
        final double cMeters = _meters(candidate, fix);
        if (cDt > 0 &&
            (cMeters <= slack ||
                cMeters / (cDt / 1000) <= AppConfig.maxPlausibleSpeedMps)) {
          return null;
        }
      }
      _jumpCandidate = fix;
      return 'jump';
    }
    return null;
  }

  bool _publishDue(CaptainLocationSample fix) {
    final DateTime? lastAt = _lastPublishAt;
    final CaptainLocationSample? published = _lastPublished;
    if (lastAt == null || published == null) return true;
    final int sinceMs = _clock().difference(lastAt).inMilliseconds;
    final bool moving = (fix.speed.isFinite && fix.speed >= 0.8) ||
        _meters(published, fix) >= 5;
    final int interval = moving
        ? AppConfig.movingPublishIntervalMs
        : AppConfig.stationaryPublishIntervalMs;
    // 50 ms slack so a 1 Hz GPS is not skipped by timer jitter.
    return sinceMs >= interval - 50;
  }

  Future<void> _publishLatest({required String reason}) async {
    final fix = _latest;
    final orderId = _orderId;
    final partnerId = _deliveryPartnerId;
    if (!_running || fix == null || orderId == null || partnerId == null) {
      return;
    }
    if (_publishing) return;
    if (_realtime.currentStatus != RealtimeConnectionStatus.connected) {
      // Offline: do not queue. The newest fix goes out on reconnect.
      return;
    }
    final published = _lastPublished;
    if (published != null &&
        published.timestamp == fix.timestamp &&
        reason == 'gps') {
      return;
    }
    _publishing = true;
    try {
      final DateTime now = _clock();
      final int? gapMs = _lastPublishAt == null
          ? null
          : now.difference(_lastPublishAt!).inMilliseconds;
      _sequence += 1;
      await _realtime.emitDeliveryLocation(
        DeliveryLocationPayload(
          orderId: orderId,
          deliveryPartnerId: partnerId,
          latitude: fix.latitude,
          longitude: fix.longitude,
          accuracy: fix.accuracy,
          heading: _validHeading(fix) ? fix.heading : _lastValidHeading,
          speed: fix.speed.isFinite && fix.speed > 0 ? fix.speed : 0,
          timestamp: fix.timestamp.toUtc(),
          sequence: _sequence,
        ),
      );
      _lastPublished = fix;
      _lastPublishAt = now;
      _debug(
        'publish seq=$_sequence reason=$reason intervalMs=${gapMs ?? -1} '
        'acc=${fix.accuracy.toStringAsFixed(1)} '
        'speed=${fix.speed.toStringAsFixed(1)} '
        'ageMs=${now.difference(fix.timestamp).inMilliseconds}',
      );
    } catch (_) {
      // Socket dropped mid-emit; the reconnect handler republishes.
    } finally {
      _publishing = false;
    }
  }

  bool _validHeading(CaptainLocationSample fix) =>
      fix.heading.isFinite &&
      fix.heading >= 0 &&
      fix.heading <= 360 &&
      fix.speed.isFinite &&
      fix.speed >= 1;

  double _ageSeconds(CaptainLocationSample s) =>
      _clock().difference(s.timestamp).inMilliseconds / 1000;

  static double _meters(CaptainLocationSample a, CaptainLocationSample b) {
    const double r = 6371000;
    final double dLat = (b.latitude - a.latitude) * math.pi / 180;
    final double dLon = (b.longitude - a.longitude) * math.pi / 180;
    final double lat1 = a.latitude * math.pi / 180;
    final double lat2 = b.latitude * math.pi / 180;
    final double h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) * math.cos(lat2) * math.sin(dLon / 2) * math.sin(dLon / 2);
    return 2 * r * math.asin(math.sqrt(h.clamp(0, 1)));
  }

  /// Development-only; never logs coordinates.
  void _debug(String message) {
    if (kReleaseMode) return;
    debugPrint('[RideXCaptain][LivePublish] $message');
  }
}
