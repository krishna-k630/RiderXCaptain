import '../../../../core/usecases/usecase.dart';

enum CaptainAvailabilityStatus {
  offline,
  checkingPermissions,
  connecting,
  online,
  busy,
  onRide,
  reconnecting,
  error,
}

abstract class AvailabilityRepository {
  Future<CaptainAvailabilityStatus> readStatus(String driverId);
  ResultFuture<CaptainAvailabilityStatus> setStatus({
    required String driverId,
    required CaptainAvailabilityStatus status,
  });
  Future<Duration> readOnlineDuration(String driverId);
  Future<void> markOnlineStarted(String driverId);
  Future<void> clearOnlineStarted(String driverId);
}
