import '../../../../core/config/app_config.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../registration/domain/entities/document_attachment.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../domain/repositories/kyc_repository.dart';

class KycRepositoryImpl implements KycRepository {
  @override
  ResultFuture<DocumentAttachment> simulateUpload({
    required DocumentType type,
    required String fileName,
    String? localPath,
    bool useDemoSample = false,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!AppConfig.isDemoAuthEnabled && useDemoSample) {
      return const Error(
        ValidationFailure('Demo sample documents are disabled in production.'),
      );
    }
    return Success(
      DocumentAttachment(
        type: type,
        localPath: useDemoSample ? null : localPath,
        demoAssetKey: useDemoSample ? 'demo_${type.name}' : null,
        fileName: useDemoSample ? 'demo_${type.name}.jpg' : fileName,
        status: DocumentSlotStatus.uploaded,
        uploadedAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  ResultFuture<DocumentAttachment> simulateVerify(
    DocumentAttachment attachment,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!attachment.hasFile) {
      return const Error(ValidationFailure('No document to verify.'));
    }
    return Success(
      attachment.copyWith(status: DocumentSlotStatus.verified, clearError: true),
    );
  }
}
