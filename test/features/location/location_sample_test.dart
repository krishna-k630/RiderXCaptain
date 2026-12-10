import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/services/location/location_tracking_service.dart';

void main() {
  test('rejects invalid zero coordinates', () {
    final sample = CaptainLocationSample(
      latitude: 0,
      longitude: 0,
      accuracy: 10,
      heading: 0,
      speed: 0,
      timestamp: DateTime.now(),
    );
    expect(sample.isValidCoordinate, isFalse);
  });

  test('accepts real-world coordinates', () {
    final sample = CaptainLocationSample(
      latitude: 19.0760,
      longitude: 72.8777,
      accuracy: 12,
      heading: 90,
      speed: 3,
      timestamp: DateTime.now(),
    );
    expect(sample.isValidCoordinate, isTrue);
    expect(sample.isAccurateEnough, isTrue);
  });
}
