import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ridex_captain/services/location/location_tracking_service.dart';
import 'package:ridex_captain/services/realtime/delivery_location_tracker.dart';
import 'package:ridex_captain/services/realtime/realtime_service.dart';

class _MockLocation extends Mock implements LocationTrackingService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(LocationTrackingMode.activeRide);
  });

  late MockRealtimeService realtime;
  late _MockLocation location;
  late DeliveryLocationTracker tracker;
  late StreamController<CaptainLocationSample> gps;
  late DateTime now;

  final DateTime t0 = DateTime.utc(2026, 12, 9, 4, 49);

  CaptainLocationSample fix({
    double lat = 17.4375,
    double lng = 78.4483,
    double accuracy = 5,
    double speed = 8.5,
    double heading = 120,
    int ms = 0,
    bool mocked = false,
  }) {
    return CaptainLocationSample(
      latitude: lat,
      longitude: lng,
      accuracy: accuracy,
      heading: heading,
      speed: speed,
      timestamp: t0.add(Duration(milliseconds: ms)),
      isMocked: mocked,
    );
  }

  Future<void> pump() => Future<void>.delayed(Duration.zero);

  setUp(() {
    realtime = MockRealtimeService();
    location = _MockLocation();
    gps = StreamController<CaptainLocationSample>.broadcast();
    now = t0;
    tracker = DeliveryLocationTracker(
      realtimeService: realtime,
      locationTrackingService: location,
      clock: () => now,
    );
    when(() => location.lastKnown).thenReturn(fix());
    when(() => location.getCurrentLocation()).thenAnswer((_) async => fix());
    when(() => location.holdActiveRideTracking(any()))
        .thenAnswer((_) async {});
    when(() => location.watchLocation(mode: any(named: 'mode')))
        .thenAnswer((_) => gps.stream);
  });

  tearDown(() async {
    await tracker.stop(disconnectSocket: false);
    await gps.close();
    await realtime.dispose();
  });

  Future<void> startTracker() async {
    await tracker.start(
      orderId: '846287r2tugjw32u4527425462424',
      deliveryPartnerId: 'DP_101',
    );
    await pump();
  }

  test('does not emit before start', () {
    expect(realtime.emittedDeliveryLocations, isEmpty);
    expect(tracker.isActive, isFalse);
  });

  test('start holds active-ride GPS and emits the fresh last fix', () async {
    await startTracker();

    verify(() => location.holdActiveRideTracking(true)).called(1);
    expect(tracker.isActive, isTrue);
    expect(realtime.emittedDeliveryLocations, hasLength(1));
    final first = realtime.emittedDeliveryLocations.first;
    expect(first.orderId, '846287r2tugjw32u4527425462424');
    expect(first.deliveryPartnerId, 'DP_101');
    expect(first.latitude, 17.4375);
    expect(first.sequence, 1);
    expect(first.toJson()['sequence'], 1);
  });

  test('publishes each new GPS fix about every second while moving', () async {
    await startTracker();
    for (int i = 1; i <= 3; i++) {
      now = t0.add(Duration(seconds: i));
      gps.add(fix(lat: 17.4375 + i * 0.0001, ms: i * 1000));
      await pump();
    }
    expect(realtime.emittedDeliveryLocations, hasLength(4));
    expect(
      realtime.emittedDeliveryLocations.map((p) => p.sequence),
      <int>[1, 2, 3, 4],
    );
  });

  test('slows to five seconds while stationary', () async {
    await startTracker();
    for (int i = 1; i <= 6; i++) {
      now = t0.add(Duration(seconds: i));
      gps.add(fix(speed: 0, ms: i * 1000));
      await pump();
    }
    // Start publish + one more at 5 s.
    expect(realtime.emittedDeliveryLocations, hasLength(2));
  });

  test('drops inaccurate, repeated, older and jumping fixes', () async {
    await startTracker();
    now = t0.add(const Duration(seconds: 2));
    gps.add(fix(accuracy: 120, ms: 2000, lat: 17.4385));
    gps.add(fix(ms: 0, lat: 17.4385)); // same GPS time as the last fix
    gps.add(fix(ms: -1000, lat: 17.4385)); // older
    gps.add(fix(ms: 2000, lat: 17.60)); // 18 km in 2 s
    await pump();
    expect(realtime.emittedDeliveryLocations, hasLength(1));
  });

  test('does not queue while offline and republishes on reconnect', () async {
    await startTracker();
    await realtime.disconnect();
    now = t0.add(const Duration(seconds: 2));
    gps.add(fix(lat: 17.4380, ms: 2000));
    now = t0.add(const Duration(seconds: 3));
    gps.add(fix(lat: 17.4385, ms: 3000));
    await pump();
    expect(realtime.emittedDeliveryLocations, hasLength(1));

    await realtime.connect(accessToken: '');
    await pump();
    expect(realtime.emittedDeliveryLocations, hasLength(2));
    expect(realtime.emittedDeliveryLocations.last.latitude, 17.4385);
  });

  test('stop releases GPS and clears the session', () async {
    await startTracker();
    await tracker.stop(disconnectSocket: false);
    verify(() => location.holdActiveRideTracking(false)).called(1);
    expect(tracker.isActive, isFalse);
    expect(tracker.activeOrderId, isNull);
    gps.add(fix(lat: 17.44, ms: 5000));
    await pump();
    expect(realtime.emittedDeliveryLocations, hasLength(1));
  });

  test('resolveDeliverySocketIds prefers test ids outside production', () {
    final ids = resolveDeliverySocketIds(rideId: 'ride_x', driverId: 'd1');
    expect(ids.orderId, '846287r2tugjw32u4527425462424');
    expect(ids.deliveryPartnerId, 'DP_101');
  });
}
