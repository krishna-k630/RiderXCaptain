import '../../features/auth/domain/entities/driver.dart';
import '../constants/app_constants.dart';

/// Resolves the post-auth destination from captain approval status.
String destinationForDriver(Driver? driver) {
  if (driver == null) return RoutePaths.login;

  final status = driver.approvalStatus;
  if (status.isRestricted) return RoutePaths.accountRestricted;
  if (status.isApproved) return RoutePaths.home;
  if (status.isPendingReview) return RoutePaths.approval;
  if (status.needsCorrection) return RoutePaths.approval;
  if (status.needsRegistration || status == ApprovalStatus.notStarted) {
    return RoutePaths.registration;
  }
  return RoutePaths.registration;
}
