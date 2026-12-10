import 'dart:math' as math;

import '../../features/rides/domain/entities/ride_enums.dart';

class GeoMath {
  const GeoMath._();

  static const double _earthRadiusMeters = 6371000;

  static double distanceMeters(GeoPoint a, GeoPoint b) {
    final dLat = _rad(b.latitude - a.latitude);
    final dLng = _rad(b.longitude - a.longitude);
    final lat1 = _rad(a.latitude);
    final lat2 = _rad(b.latitude);
    final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) * math.cos(lat2) * math.sin(dLng / 2) * math.sin(dLng / 2);
    return 2 * _earthRadiusMeters * math.asin(math.sqrt(h));
  }

  static Duration estimateDuration(double distanceMeters, {double speedMps = 8.3}) {
    final seconds = (distanceMeters / speedMps).round().clamp(60, 7200);
    return Duration(seconds: seconds);
  }

  static List<GeoPoint> interpolate(GeoPoint a, GeoPoint b, {int steps = 24}) {
    if (steps < 2) return [a, b];
    return List.generate(steps + 1, (i) {
      final t = i / steps;
      return GeoPoint(
        latitude: a.latitude + (b.latitude - a.latitude) * t,
        longitude: a.longitude + (b.longitude - a.longitude) * t,
      );
    });
  }

  static double _rad(double deg) => deg * math.pi / 180;
}
