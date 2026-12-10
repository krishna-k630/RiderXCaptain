import 'package:uuid/uuid.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../auth/domain/entities/driver.dart';
import '../../domain/entities/registration_draft.dart';
import '../../domain/entities/registration_enums.dart';

abstract class RegistrationRemoteDataSource {
  Future<RegistrationDraft> submit(RegistrationDraft draft);
}

/// DEMO submission — does not transmit real KYC or banking data.
class DemoRegistrationRemoteDataSource implements RegistrationRemoteDataSource {
  DemoRegistrationRemoteDataSource({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  @override
  Future<RegistrationDraft> submit(RegistrationDraft draft) async {
    if (!AppConfig.isDemoAuthEnabled) {
      throw const ServerException(
        'Registration API is not configured for production.',
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!draft.canSubmit) {
      throw const ServerException(
        'Registration is incomplete. Finish all required steps.',
      );
    }
    final reference =
        'RXC-${_uuid.v4().substring(0, 8).toUpperCase()}';
    return draft.copyWith(
      applicationReference: reference,
      submittedAt: DateTime.now().toUtc(),
      approvalStatus: ApprovalStatus.submitted,
      currentStep: RegistrationStep.review,
      updatedAt: DateTime.now().toUtc(),
    );
  }
}
