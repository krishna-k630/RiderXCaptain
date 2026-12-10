import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/driver.dart';
import '../entities/dashboard_snapshot.dart';

abstract class DashboardRepository {
  ResultFuture<DashboardSnapshot> load({
    required Driver driver,
    required Duration onlineDuration,
  });
}
