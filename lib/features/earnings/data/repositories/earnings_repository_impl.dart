import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/earnings_summary.dart';
import '../../domain/repositories/earnings_repository.dart';

/// Local earnings — new captains start at zero. No fabricated income.
class EarningsRepositoryImpl implements EarningsRepository {
  @override
  ResultFuture<EarningsSummary> todaySummary({
    required String driverId,
    required Duration onlineDuration,
  }) async {
    // Persist completed demo rides in Phase 6. Phase 3 shows zeros.
    return Success(
      EarningsSummary(
        todayEarnings: 0,
        completedRides: 0,
        onlineDuration: onlineDuration,
        averagePerRide: 0,
        dailyTarget: 1000,
        incentiveProgress: 0,
      ),
    );
  }
}
