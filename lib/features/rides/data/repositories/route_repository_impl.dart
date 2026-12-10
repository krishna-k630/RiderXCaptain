import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/geo_math.dart';
import '../../../../core/utils/polyline_decoder.dart';
import '../../domain/entities/ride_enums.dart';
import '../../domain/entities/route_info.dart';
import '../../domain/repositories/route_repository.dart';

/// Production path: mobile → RideX backend route-service → Google Routes API.
/// Demo path: approximate geometry without calling Google from the device.
class RouteRepositoryImpl implements RouteRepository {
  RouteRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  static const _fieldMask =
      'routes.distanceMeters,routes.duration,routes.polyline.encodedPolyline';

  @override
  ResultFuture<RouteInfo> computeRoute({
    required GeoPoint origin,
    required GeoPoint destination,
    List<GeoPoint> intermediates = const [],
  }) async {
    if (!origin.isValid || !destination.isValid) {
      return const Error(ValidationFailure('Invalid route coordinates.'));
    }

    if (AppConfig.hasApiBaseUrl) {
      try {
        final response = await _apiClient.dio.post<Map<String, dynamic>>(
          '/v1/routes/compute',
          data: {
            'origin': origin.toJson(),
            'destination': destination.toJson(),
            'intermediates': intermediates.map((e) => e.toJson()).toList(),
            // Backend must call:
            // POST https://routes.googleapis.com/directions/v2:computeRoutes
            // with field mask: $_fieldMask
            'fieldMask': _fieldMask,
          },
        );
        final data = response.data;
        if (data == null) {
          return const Error(ServerFailure('Empty route response.'));
        }
        return Success(_parseBackendRoute(data));
      } on DioException catch (e) {
        if (e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout) {
          return const Error(NetworkFailure());
        }
        // Fall through to approximate demo geometry.
      } catch (_) {
        // Fall through.
      }
    }

    return Success(_approximate(origin, destination, intermediates));
  }

  RouteInfo _parseBackendRoute(Map<String, dynamic> data) {
    final encoded = data['encodedPolyline'] as String? ?? '';
    final points = encoded.isNotEmpty
        ? PolylineDecoder.decode(encoded)
        : const <GeoPoint>[];
    final durationRaw = data['duration'] as String? ?? '0s';
    final seconds = int.tryParse(durationRaw.replaceAll('s', '')) ?? 0;
    return RouteInfo(
      distanceMeters: (data['distanceMeters'] as num?)?.toDouble() ?? 0,
      duration: Duration(seconds: seconds),
      encodedPolyline: encoded,
      points: points,
      isApproximate: data['isApproximate'] == true,
    );
  }

  RouteInfo _approximate(
    GeoPoint origin,
    GeoPoint destination,
    List<GeoPoint> intermediates,
  ) {
    final waypoints = [origin, ...intermediates, destination];
    final points = <GeoPoint>[];
    var total = 0.0;
    for (var i = 0; i < waypoints.length - 1; i++) {
      final segment = GeoMath.interpolate(waypoints[i], waypoints[i + 1]);
      if (points.isNotEmpty) segment.removeAt(0);
      points.addAll(segment);
      total += GeoMath.distanceMeters(waypoints[i], waypoints[i + 1]);
    }
    // Road factor for demo ETA/distance.
    total *= 1.25;
    final encoded = PolylineDecoder.encode(points);
    return RouteInfo(
      distanceMeters: total,
      duration: GeoMath.estimateDuration(total),
      encodedPolyline: encoded,
      points: points,
      isApproximate: true,
    );
  }
}
