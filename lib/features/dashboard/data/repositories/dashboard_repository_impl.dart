import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/driver.dart';
import '../../../earnings/domain/repositories/earnings_repository.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../../registration/domain/repositories/registration_repository.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({
    required EarningsRepository earningsRepository,
    required RegistrationRepository registrationRepository,
  })  : _earningsRepository = earningsRepository,
        _registrationRepository = registrationRepository;

  final EarningsRepository _earningsRepository;
  final RegistrationRepository _registrationRepository;

  @override
  ResultFuture<DashboardSnapshot> load({
    required Driver driver,
    required Duration onlineDuration,
  }) async {
    final earningsResult = await _earningsRepository.todaySummary(
      driverId: driver.id,
      onlineDuration: onlineDuration,
    );

    return earningsResult.fold(
      (failure) async => Error(failure),
      (earnings) async {
        VehicleCategory? category;
        final draftResult =
            await _registrationRepository.loadDraft(driver.id);
        draftResult.fold((_) {}, (draft) {
          category = draft?.vehicle.category;
        });

        return Success(
          DashboardSnapshot(
            driverId: driver.id,
            displayName: driver.displayName,
            rating: driver.rating > 0 ? driver.rating : 5.0,
            acceptanceRate: driver.isApproved ? 100 : 0,
            vehicleCategory: category,
            earnings: earnings,
            profilePhotoKey: driver.profilePhotoUrl,
          ),
        );
      },
    );
  }
}
