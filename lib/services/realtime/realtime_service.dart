import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../core/config/app_config.dart';
import '../../features/registration/domain/entities/registration_enums.dart';
import '../location/location_tracking_service.dart';
import 'delivery_location_payload.dart';

enum RealtimeConnectionStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}

class DriverLocationPayload {
  const DriverLocationPayload({
    required this.driverId,
    required this.vehicleCategory,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.heading,
    required this.speed,
    required this.timestamp,
    required this.sequence,
    this.activeRideId,
  });

  final String driverId;
  final VehicleCategory? vehicleCategory;
  final double latitude;
  final double longitude;
  final double accuracy;
  final double heading;
  final double speed;
  final DateTime timestamp;
  final int sequence;
  final String? activeRideId;

  Map<String, dynamic> toJson() => {
        'driverId': driverId,
        'vehicleCategory': vehicleCategory?.name,
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'heading': heading,
        'speed': speed,
        'timestamp': timestamp.toUtc().toIso8601String(),
        'sequence': sequence,
        'activeRideId': activeRideId,
      };
}

/// Shared realtime contract. `delivery:location` is for active rides only.
abstract class RealtimeService {
  Stream<RealtimeConnectionStatus> get connectionStatus;
  RealtimeConnectionStatus get currentStatus;
  Stream<Map<String, dynamic>> get rideRequestPayloads;
  Stream<String> get socketErrors;

  Future<void> connect({required String accessToken});
  Future<void> disconnect();

  Future<void> publishOnline({required String driverId});
  Future<void> publishOffline({required String driverId});

  /// Legacy/generic location publish — must NOT emit `delivery:location`
  /// while the captain is only online (no accepted ride).
  Future<void> publishLocation(DriverLocationPayload payload);

  /// Active-ride socket event used by the delivery tracker.
  Future<void> emitDeliveryLocation(DeliveryLocationPayload payload);

  Future<void> subscribeRideRequests();
  Future<void> unsubscribeRideRequests();
}

/// Local demo realtime — no network. Availability is local-only.
class MockRealtimeService implements RealtimeService {
  final _statusController =
      StreamController<RealtimeConnectionStatus>.broadcast();
  final _rideRequestController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _errorController = StreamController<String>.broadcast();
  RealtimeConnectionStatus _status = RealtimeConnectionStatus.disconnected;
  int _sequence = 0;
  bool _subscribed = false;
  final List<DeliveryLocationPayload> emittedDeliveryLocations = [];

  @override
  Stream<RealtimeConnectionStatus> get connectionStatus =>
      _statusController.stream;

  @override
  RealtimeConnectionStatus get currentStatus => _status;

  @override
  Stream<Map<String, dynamic>> get rideRequestPayloads =>
      _rideRequestController.stream;

  @override
  Stream<String> get socketErrors => _errorController.stream;

  void _emit(RealtimeConnectionStatus status) {
    _status = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  @override
  Future<void> connect({required String accessToken}) async {
    _emit(RealtimeConnectionStatus.connecting);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _emit(RealtimeConnectionStatus.connected);
  }

  @override
  Future<void> disconnect() async {
    await unsubscribeRideRequests();
    _emit(RealtimeConnectionStatus.disconnected);
  }

  @override
  Future<void> publishOnline({required String driverId}) async {}

  @override
  Future<void> publishOffline({required String driverId}) async {}

  @override
  Future<void> publishLocation(DriverLocationPayload payload) async {
    _sequence = payload.sequence;
  }

  @override
  Future<void> emitDeliveryLocation(DeliveryLocationPayload payload) async {
    emittedDeliveryLocations.add(payload);
  }

  @override
  Future<void> subscribeRideRequests() async {
    _subscribed = true;
  }

  @override
  Future<void> unsubscribeRideRequests() async {
    _subscribed = false;
  }

  void pushRideRequestPayload(Map<String, dynamic> payload) {
    if (!_subscribed || _rideRequestController.isClosed) return;
    _rideRequestController.add(payload);
  }

  int nextSequence() => ++_sequence;

  Future<void> dispose() async {
    await _statusController.close();
    await _rideRequestController.close();
    await _errorController.close();
  }
}

/// Socket.IO realtime — emits `delivery:location` for accepted rides only.
class SocketRealtimeService implements RealtimeService {
  SocketRealtimeService({required this.socketUrl});

  final String socketUrl;
  final _statusController =
      StreamController<RealtimeConnectionStatus>.broadcast();
  final _rideRequestController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _errorController = StreamController<String>.broadcast();

  RealtimeConnectionStatus _status = RealtimeConnectionStatus.disconnected;
  io.Socket? _socket;
  Completer<void>? _connectCompleter;
  bool _subscribed = false;

  @override
  Stream<RealtimeConnectionStatus> get connectionStatus =>
      _statusController.stream;

  @override
  RealtimeConnectionStatus get currentStatus => _status;

  @override
  Stream<Map<String, dynamic>> get rideRequestPayloads =>
      _rideRequestController.stream;

  @override
  Stream<String> get socketErrors => _errorController.stream;

  void _setStatus(RealtimeConnectionStatus status) {
    _status = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  String get _normalizedUrl {
    final trimmed = socketUrl.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  @override
  Future<void> connect({required String accessToken}) async {
    if (_normalizedUrl.isEmpty) {
      _setStatus(RealtimeConnectionStatus.error);
      throw StateError('SOCKET_URL is not configured.');
    }
    if (_socket?.connected == true) {
      _setStatus(RealtimeConnectionStatus.connected);
      return;
    }
    if (_connectCompleter != null) {
      return _connectCompleter!.future;
    }
    // Socket.IO is already reconnecting this socket. Disposing it here would
    // restart the handshake on every call and never let it finish.
    if (_socket != null && _status == RealtimeConnectionStatus.reconnecting) {
      return;
    }

    _connectCompleter = Completer<void>();
    _setStatus(
      _socket == null
          ? RealtimeConnectionStatus.connecting
          : RealtimeConnectionStatus.reconnecting,
    );

    try {
      _socket?.dispose();
      _socket = io.io(
        _normalizedUrl,
        io.OptionBuilder()
            .setTransports(['websocket'])
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionAttempts(999)
            .setReconnectionDelay(2000)
            .setExtraHeaders({
              if (accessToken.isNotEmpty) 'Authorization': 'Bearer $accessToken',
            })
            .setAuth(accessToken.isEmpty ? {} : {'token': accessToken})
            .build(),
      );

      _socket!
        ..onConnect((_) {
          _setStatus(RealtimeConnectionStatus.connected);
          if (!(_connectCompleter?.isCompleted ?? true)) {
            _connectCompleter?.complete();
          }
        })
        ..onDisconnect((reason) {
          // Socket.IO reconnects by itself except after a deliberate disconnect.
          _setStatus(
            reason == 'io client disconnect' ||
                    reason == 'io server disconnect'
                ? RealtimeConnectionStatus.disconnected
                : RealtimeConnectionStatus.reconnecting,
          );
        })
        ..onConnectError((error) {
          _setStatus(RealtimeConnectionStatus.error);
          _pushError('connect_error: $error');
          if (!(_connectCompleter?.isCompleted ?? true)) {
            _connectCompleter?.completeError(
              StateError('Socket connect failed: $error'),
            );
          }
        })
        ..on('error', (error) {
          _pushError('$error');
        })
        ..onReconnect((_) {
          _setStatus(RealtimeConnectionStatus.connected);
        })
        ..onReconnectAttempt((_) {
          _setStatus(RealtimeConnectionStatus.reconnecting);
        });

      // Force connect if not auto.
      _socket!.connect();

      await _connectCompleter!.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () {
          _setStatus(RealtimeConnectionStatus.error);
          throw TimeoutException('Socket connection timed out');
        },
      );
    } finally {
      _connectCompleter = null;
    }
  }

  void _pushError(String message) {
    if (!_errorController.isClosed) {
      _errorController.add(message);
    }
  }

  @override
  Future<void> disconnect() async {
    await unsubscribeRideRequests();
    final socket = _socket;
    _socket = null;
    socket?.disconnect();
    socket?.dispose();
    _setStatus(RealtimeConnectionStatus.disconnected);
  }

  @override
  Future<void> publishOnline({required String driverId}) async {
    _socket?.emit('driver:online', {'driverId': driverId});
  }

  @override
  Future<void> publishOffline({required String driverId}) async {
    _socket?.emit('driver:offline', {'driverId': driverId});
  }

  @override
  Future<void> publishLocation(DriverLocationPayload payload) async {
    // Intentionally no-op for delivery tracking.
    // Active-ride positions go through [emitDeliveryLocation] only.
  }

  @override
  Future<void> emitDeliveryLocation(DeliveryLocationPayload payload) async {
    final socket = _socket;
    if (socket == null || !socket.connected) {
      throw StateError('Socket not connected; cannot emit delivery:location');
    }
    socket.emit('delivery:location', payload.toJson());
  }

  @override
  Future<void> subscribeRideRequests() async {
    _subscribed = true;
    _socket?.on('ride:request', (data) {
      if (!_subscribed || data is! Map) return;
      _rideRequestController.add(Map<String, dynamic>.from(data));
    });
  }

  @override
  Future<void> unsubscribeRideRequests() async {
    _subscribed = false;
    _socket?.off('ride:request');
  }
}

DriverLocationPayload payloadFromSample({
  required String driverId,
  required CaptainLocationSample sample,
  required int sequence,
  VehicleCategory? vehicleCategory,
  String? activeRideId,
}) {
  return DriverLocationPayload(
    driverId: driverId,
    vehicleCategory: vehicleCategory,
    latitude: sample.latitude,
    longitude: sample.longitude,
    accuracy: sample.accuracy,
    heading: sample.heading,
    speed: sample.speed,
    timestamp: sample.timestamp,
    sequence: sequence,
    activeRideId: activeRideId,
  );
}

/// Resolves socket order / partner IDs (test overrides for sandbox).
({String orderId, String deliveryPartnerId}) resolveDeliverySocketIds({
  required String rideId,
  required String driverId,
}) {
  if (AppConfig.useSocketTestIds && !AppConfig.isProduction) {
    return (
      orderId: AppConfig.socketTestOrderId,
      deliveryPartnerId: AppConfig.socketTestDeliveryPartnerId,
    );
  }
  return (orderId: rideId, deliveryPartnerId: driverId);
}
