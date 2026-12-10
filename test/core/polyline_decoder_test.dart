import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/core/utils/polyline_decoder.dart';
import 'package:ridex_captain/features/rides/domain/entities/ride_enums.dart';

void main() {
  test('encode/decode round trip', () {
    const points = [
      GeoPoint(latitude: 12.9716, longitude: 77.5946),
      GeoPoint(latitude: 12.9750, longitude: 77.6000),
      GeoPoint(latitude: 12.9800, longitude: 77.6100),
    ];
    final encoded = PolylineDecoder.encode(points);
    final decoded = PolylineDecoder.decode(encoded);
    expect(decoded.length, points.length);
    for (var i = 0; i < points.length; i++) {
      expect(decoded[i].latitude, closeTo(points[i].latitude, 0.0001));
      expect(decoded[i].longitude, closeTo(points[i].longitude, 0.0001));
    }
  });
}
