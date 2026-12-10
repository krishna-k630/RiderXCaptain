import 'package:equatable/equatable.dart';

import 'ride_enums.dart';

class RouteInfo extends Equatable {
  const RouteInfo({
    required this.distanceMeters,
    required this.duration,
    required this.encodedPolyline,
    required this.points,
    this.isApproximate = false,
  });

  final double distanceMeters;
  final Duration duration;
  final String encodedPolyline;
  final List<GeoPoint> points;
  final bool isApproximate;

  @override
  List<Object?> get props =>
      [distanceMeters, duration, encodedPolyline, points, isApproximate];
}
