import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../../kyc/domain/repositories/kyc_repository.dart';
import '../../domain/entities/document_attachment.dart';
import '../../domain/entities/driving_licence_info.dart';
import '../../domain/entities/registration_enums.dart';

class DrivingLicenceBloc extends Cubit<DrivingLicenceInfo> {
  DrivingLicenceBloc({
    required DrivingLicenceInfo initial,
    required KycRepository kycRepository,
  })  : _kycRepository = kycRepository,
        super(initial);

  final KycRepository _kycRepository;

  void update(DrivingLicenceInfo info) => emit(info);

  String? validate() {
    return Validators.licenceNumber(state.licenceNumber) ??
        Validators.requiredField(state.holderName, field: 'Licence holder name') ??
        Validators.dateRequired(state.issueDate, field: 'Issue date') ??
        Validators.notExpired(state.expiryDate, field: 'Driving licence') ??
        (!state.front.hasFile ? 'Upload licence front image' : null) ??
        (!state.back.hasFile ? 'Upload licence back image' : null);
  }

  Future<void> upload({
    required DocumentType type,
    required String fileName,
    String? localPath,
    bool useDemoSample = false,
  }) async {
    final uploading = DocumentAttachment(
      type: type,
      status: DocumentSlotStatus.uploading,
      fileName: fileName,
    );
    emit(
      type == DocumentType.licenceFront
          ? state.copyWith(front: uploading)
          : state.copyWith(back: uploading),
    );
    final result = await _kycRepository.simulateUpload(
      type: type,
      fileName: fileName,
      localPath: localPath,
      useDemoSample: useDemoSample,
    );
    result.fold(
      (failure) {
        final errored = uploading.copyWith(
          status: DocumentSlotStatus.error,
          errorMessage: failure.message,
        );
        emit(
          type == DocumentType.licenceFront
              ? state.copyWith(front: errored)
              : state.copyWith(back: errored),
        );
      },
      (attachment) {
        emit(
          type == DocumentType.licenceFront
              ? state.copyWith(front: attachment)
              : state.copyWith(back: attachment),
        );
      },
    );
  }

  void remove(DocumentType type) {
    emit(
      type == DocumentType.licenceFront
          ? state.copyWith(
              front: const DocumentAttachment(type: DocumentType.licenceFront),
            )
          : state.copyWith(
              back: const DocumentAttachment(type: DocumentType.licenceBack),
            ),
    );
  }
}
