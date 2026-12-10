import '../../../../core/usecases/usecase.dart';
import '../../../../services/location/location_tracking_service.dart';

class ResolvedAddress {
  const ResolvedAddress({
    required this.formatted,
    this.plusCode,
    this.isPlusCodeOnly = false,
  });

  final String formatted;
  final String? plusCode;
  final bool isPlusCodeOnly;
}

abstract class LocationRepository {
  Future<bool> isGpsEnabled();
  Future<LocationPermissionPhase> permissionStatus();
  Future<LocationPermissionPhase> requestPermission();
  Future<bool> openLocationSettings();
  Future<bool> openAppSettings();
  ResultFuture<CaptainLocationSample> currentLocation();
  Stream<CaptainLocationSample> watch({required LocationTrackingMode mode});
  Future<void> stopTracking();
  ResultFuture<ResolvedAddress> reverseGeocode({
    required double latitude,
    required double longitude,
  });
  CaptainLocationSample? get lastKnown;
}
