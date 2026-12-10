import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../core/config/app_config.dart';
import '../location/location_tracking_service.dart';
import 'delivery_location_payload.dart';
import 'realtime_service.dart';

/// Emits `delivery:location` every N seconds **only** while an accepted ride
/// session is active. Does not queue stale samples — always uses the latest GPS.
class DeliveryLocationTracker {
  DeliveryLocationTracker({
    required RealtimeService realtimeService,
    required LocationTrackingService locationTrackingService,
    Connectivity? connectivity,
  })  : _realtime = realtimeService,
        _location = locationTrackingService,
        _connectivity = connectivity ?? Connectivity();

  final RealtimeService _realtime;
  final LocationTrackingService _location;
  final Connectivity _connectivity;

  Timer? _timer;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  String? _orderId;
  String? _deliveryPartnerId;
  String? _accessToken;
  bool _running = false;
  bool _tickInFlight = false;

  bool get isActive => _running;
  String? get activeOrderId => _orderId;

  Future<void> start({
    required String orderId,
    required String deliveryPartnerId,
    String? accessToken,
  }) async {
    // Restart cleanly for a new accepted ride (no duplicate timers).
    await stop(disconnectSocket: false);

    _orderId = orderId;
    _deliveryPartnerId = deliveryPartnerId;
    _accessToken = accessToken;
    _running = true;

    await _ensureConnectivityListener();
    await _realtime.connect(accessToken: accessToken ?? '');
    await _emitLatest();

    _timer = Timer.periodic(AppConfig.deliveryLocationEmitInterval, (_) {
      unawaited(_emitLatest());
    });
  }

  Future<void> stop({bool disconnectSocket = true}) async {
    _timer?.cancel();
    _timer = null;
    _running = false;
    _orderId = null;
    _deliveryPartnerId = null;
    _accessToken = null;
    _tickInFlight = false;
    await _connectivitySub?.cancel();
    _connectivitySub = null;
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

  /// Resume after connectivity restore — only if an accepted ride session exists.
  Future<void> resumeIfNeeded({String? accessToken}) async {
    final orderId = _orderId;
    final partnerId = _deliveryPartnerId;
    if (!_running || orderId == null || partnerId == null) return;

    try {
      await _realtime.connect(accessToken: accessToken ?? _accessToken ?? '');
    } catch (_) {
      return;
    }

    if (_timer == null) {
      await _emitLatest();
      _timer = Timer.periodic(AppConfig.deliveryLocationEmitInterval, (_) {
        unawaited(_emitLatest());
      });
    } else {
      await _emitLatest();
    }
  }

  Future<void> _emitLatest() async {
    if (!_running || _tickInFlight) return;
    final orderId = _orderId;
    final partnerId = _deliveryPartnerId;
    if (orderId == null || partnerId == null) return;

    _tickInFlight = true;
    try {
      if (_realtime.currentStatus != RealtimeConnectionStatus.connected) {
        await _realtime.connect(accessToken: _accessToken ?? '');
      }

      var sample = _location.lastKnown;
      if (sample == null || !sample.isValidCoordinate || sample.isStale) {
        sample = await _location.getCurrentLocation();
      }
      if (sample == null || !sample.isValidCoordinate) return;

      // Never queue outdated points — emit only this freshest sample.
      await _realtime.emitDeliveryLocation(
        DeliveryLocationPayload(
          orderId: orderId,
          deliveryPartnerId: partnerId,
          latitude: sample.latitude,
          longitude: sample.longitude,
          accuracy: sample.accuracy,
          heading: sample.heading.isNaN ? 0 : sample.heading,
          speed: sample.speed.isNaN ? 0 : sample.speed,
          timestamp: sample.timestamp.toUtc(),
        ),
      );
    } catch (_) {
      // Keep session alive; next tick / reconnect resumes.
    } finally {
      _tickInFlight = false;
    }
  }
}
