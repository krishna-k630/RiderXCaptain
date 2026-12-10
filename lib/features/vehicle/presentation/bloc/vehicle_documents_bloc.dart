import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../kyc/domain/repositories/kyc_repository.dart';
import '../../../registration/domain/entities/document_attachment.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../../registration/domain/entities/vehicle_documents.dart';

class VehicleDocumentsBloc extends Cubit<VehicleDocuments> {
  VehicleDocumentsBloc({
    required VehicleDocuments initial,
    required KycRepository kycRepository,
  })  : _kycRepository = kycRepository,
        super(initial);

  final KycRepository _kycRepository;

  void updateItem(VehicleDocumentItem item) => emit(state.upsert(item));

  String? validate() {
    if (!state.isComplete) {
      final expired = state.expiredRequired;
      if (expired.isNotEmpty) {
        return '${expired.first.type.name.toUpperCase()} is expired';
      }
      return 'Complete all required vehicle documents';
    }
    return null;
  }

  Future<void> upload({
    required DocumentType type,
    required String fileName,
    String? localPath,
    bool useDemoSample = false,
  }) async {
    final current = state.items.firstWhere(
      (e) => e.type == type,
      orElse: () => VehicleDocumentItem(
        type: type,
        attachment: DocumentAttachment(type: type),
      ),
    );
    updateItem(
      current.copyWith(
        attachment: current.attachment.copyWith(
          status: DocumentSlotStatus.uploading,
          fileName: fileName,
        ),
      ),
    );
    final result = await _kycRepository.simulateUpload(
      type: type,
      fileName: fileName,
      localPath: localPath,
      useDemoSample: useDemoSample,
    );
    result.fold(
      (failure) {
        updateItem(
          current.copyWith(
            attachment: current.attachment.copyWith(
              status: DocumentSlotStatus.error,
              errorMessage: failure.message,
            ),
          ),
        );
      },
      (attachment) => updateItem(current.copyWith(attachment: attachment)),
    );
  }

  void remove(DocumentType type) {
    final current = state.items.firstWhere((e) => e.type == type);
    updateItem(
      current.copyWith(attachment: DocumentAttachment(type: type)),
    );
  }
}
