import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/features/earnings/data/repositories/earnings_repository_impl.dart';

void main() {
  test('new captain earnings start at zero', () async {
    final repo = EarningsRepositoryImpl();
    final result = await repo.todaySummary(
      driverId: 'new-captain',
      onlineDuration: const Duration(minutes: 12),
    );
    result.fold(
      (failure) => fail(failure.message),
      (summary) {
        expect(summary.todayEarnings, 0);
        expect(summary.completedRides, 0);
        expect(summary.averagePerRide, 0);
        expect(summary.isDemoSample, isFalse);
        expect(summary.onlineDuration, const Duration(minutes: 12));
      },
    );
  });
}
