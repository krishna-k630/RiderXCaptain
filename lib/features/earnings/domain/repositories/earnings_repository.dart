import '../../../../core/usecases/usecase.dart';
import '../entities/earnings_summary.dart';

abstract class EarningsRepository {
  ResultFuture<EarningsSummary> todaySummary({
    required String driverId,
    required Duration onlineDuration,
  });
}
