import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../services/storage/local_storage_service.dart';
import '../../domain/repositories/availability_repository.dart';

class AvailabilityRepositoryImpl implements AvailabilityRepository {
  AvailabilityRepositoryImpl(this._local);

  final LocalStorageService _local;

  String _statusKey(String driverId) => 'availability_status_$driverId';
  String _onlineSinceKey(String driverId) => 'availability_online_since_$driverId';

  @override
  Future<CaptainAvailabilityStatus> readStatus(String driverId) async {
    final raw = await _local.getString(_statusKey(driverId));
    return CaptainAvailabilityStatus.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => CaptainAvailabilityStatus.offline,
    );
  }

  @override
  ResultFuture<CaptainAvailabilityStatus> setStatus({
    required String driverId,
    required CaptainAvailabilityStatus status,
  }) async {
    try {
      await _local.setString(_statusKey(driverId), status.name);
      if (status == CaptainAvailabilityStatus.online) {
        await markOnlineStarted(driverId);
      }
      if (status == CaptainAvailabilityStatus.offline) {
        await clearOnlineStarted(driverId);
      }
      return Success(status);
    } catch (_) {
      return const Error(CacheFailure('Failed to persist availability'));
    }
  }

  @override
  Future<Duration> readOnlineDuration(String driverId) async {
    final raw = await _local.getString(_onlineSinceKey(driverId));
    if (raw == null) return Duration.zero;
    final started = DateTime.tryParse(raw);
    if (started == null) return Duration.zero;
    return DateTime.now().toUtc().difference(started);
  }

  @override
  Future<void> markOnlineStarted(String driverId) async {
    final existing = await _local.getString(_onlineSinceKey(driverId));
    if (existing != null) return;
    await _local.setString(
      _onlineSinceKey(driverId),
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  @override
  Future<void> clearOnlineStarted(String driverId) async {
    await _local.remove(_onlineSinceKey(driverId));
  }
}
