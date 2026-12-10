import '../../../../core/usecases/usecase.dart';
import '../entities/registration_draft.dart';

abstract class RegistrationRepository {
  ResultFuture<RegistrationDraft?> loadDraft(String driverId);

  ResultFuture<RegistrationDraft> saveDraft(RegistrationDraft draft);

  ResultFuture<RegistrationDraft> submit(RegistrationDraft draft);

  ResultFuture<void> clearDraft(String driverId);
}
