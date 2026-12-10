import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/driver.dart';
import '../entities/approval_application.dart';

abstract class ApprovalRepository {
  ResultFuture<ApprovalApplication> getApplication(String driverId);

  ResultFuture<ApprovalApplication> refresh(String driverId);

  /// DEMO ONLY — simulates backend approval. Disabled in production.
  ResultFuture<ApprovalApplication> demoSetStatus({
    required String driverId,
    required ApprovalStatus status,
    List<String> rejectionReasons,
  });

  ResultFuture<ApprovalApplication> markResubmissionStarted(String driverId);
}
