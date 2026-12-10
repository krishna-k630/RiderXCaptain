import '../../../../core/usecases/usecase.dart';
import '../../../registration/domain/entities/document_attachment.dart';
import '../../../registration/domain/entities/registration_enums.dart';

/// Simulated document verification. Production KYC stays on the backend.
abstract class KycRepository {
  ResultFuture<DocumentAttachment> simulateUpload({
    required DocumentType type,
    required String fileName,
    String? localPath,
    bool useDemoSample = false,
  });

  ResultFuture<DocumentAttachment> simulateVerify(DocumentAttachment attachment);
}
