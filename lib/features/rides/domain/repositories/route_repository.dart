import '../../../../core/usecases/usecase.dart';
import '../entities/ride_enums.dart';
import '../entities/route_info.dart';

abstract class RouteRepository {
  ResultFuture<RouteInfo> computeRoute({
    required GeoPoint origin,
    required GeoPoint destination,
    List<GeoPoint> intermediates = const [],
  });
}
