import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ridex_captain/services/location/location_tracking_service.dart';
import 'package:ridex_captain/services/realtime/delivery_location_tracker.dart';
import 'package:ridex_captain/services/realtime/realtime_service.dart';

class _MockLocation extends Mock implements LocationTrackingService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockRealtimeService realtime;
  late _MockLocation location;
  late DeliveryLocationTracker tracker;

  final sample = CaptainLocationSample(
    latitude: 17.4375,
    longitude: 78.4483,
    accuracy: 5.2,
    heading: 120.5,
    speed: 8.5,
    timestamp: DateTime.utc(2026, 12, 9, 4, 49),
  );

  setUp(() {
    realtime = MockRealtimeService();
    location = _MockLocation();
    tracker = DeliveryLocationTracker(
      realtimeService: realtime,
      locationTrackingService: location,
    );
    when(() => location.lastKnown).thenReturn(sample);
    when(() => location.getCurrentLocation()).thenAnswer((_) async => sample);
  });

  tearDown(() async {
    await tracker.stop(disconnectSocket: false);
    await realtime.dispose();
  });

  test('does not emit before start', () {
    expect(realtime.emittedDeliveryLocations, isEmpty);
    expect(tracker.isActive, isFalse);
  });

  test('start emits an immediate delivery:location payload', () async {
    await tracker.start(
      orderId: '846287r2tugjw32u4527425462424',
      deliveryPartnerId: 'DP_101',
    );

    expect(tracker.isActive, isTrue);
    expect(realtime.emittedDeliveryLocations, isNotEmpty);
    final first = realtime.emittedDeliveryLocations.first;
    expect(first.orderId, '846287r2tugjw32u4527425462424');
    expect(first.deliveryPartnerId, 'DP_101');
    expect(first.latitude, 17.4375);
    expect(first.longitude, 78.4483);
  });

  test('stop clears session and prevents further tracking state', () async {
    await tracker.start(
      orderId: '846287r2tugjw32u4527425462424',
      deliveryPartnerId: 'DP_101',
    );
    await tracker.stop(disconnectSocket: false);
    expect(tracker.isActive, isFalse);
    expect(tracker.activeOrderId, isNull);
  });

  test('resolveDeliverySocketIds prefers test ids outside production', () {
    final ids = resolveDeliverySocketIds(rideId: 'ride_x', driverId: 'd1');
    expect(ids.orderId, '846287r2tugjw32u4527425462424');
    expect(ids.deliveryPartnerId, 'DP_101');
  });
}
