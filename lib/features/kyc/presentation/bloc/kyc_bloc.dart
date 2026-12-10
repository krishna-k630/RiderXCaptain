import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../registration/domain/entities/document_attachment.dart';
import '../../../registration/domain/entities/identity_documents.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../domain/repositories/kyc_repository.dart';

part 'kyc_event.dart';
part 'kyc_state.dart';

class KycBloc extends Bloc<KycEvent, KycState> {
  KycBloc({
    required KycRepository kycRepository,
    required IdentityDocuments initial,
  })  : _kycRepository = kycRepository,
        super(KycState(identity: initial)) {
    on<KycAadhaarNumberChanged>((e, emit) {
      emit(state.copyWith(
        identity: state.identity.copyWith(aadhaarNumber: e.value),
      ));
    });
    on<KycPanNumberChanged>((e, emit) {
      emit(state.copyWith(
        identity: state.identity.copyWith(panNumber: e.value.toUpperCase()),
      ));
    });
    on<KycDocumentUploadRequested>(_onUpload);
    on<KycDocumentRemoved>(_onRemoved);
  }

  final KycRepository _kycRepository;

  Future<void> _onUpload(
    KycDocumentUploadRequested event,
    Emitter<KycState> emit,
  ) async {
    emit(state.copyWith(busyType: event.type));
    final result = await _kycRepository.simulateUpload(
      type: event.type,
      fileName: event.fileName,
      localPath: event.localPath,
      useDemoSample: event.useDemoSample,
    );
    result.fold(
      (failure) => emit(state.copyWith(message: failure.message, clearBusy: true)),
      (attachment) {
        final identity = switch (event.type) {
          DocumentType.aadhaar =>
            state.identity.copyWith(aadhaar: attachment),
          DocumentType.pan => state.identity.copyWith(pan: attachment),
          DocumentType.profilePhoto =>
            state.identity.copyWith(profilePhoto: attachment),
          _ => state.identity,
        };
        emit(state.copyWith(identity: identity, clearBusy: true, clearMessage: true));
      },
    );
  }

  void _onRemoved(KycDocumentRemoved event, Emitter<KycState> emit) {
    DocumentAttachment empty(DocumentType type) => DocumentAttachment(type: type);
    final identity = switch (event.type) {
      DocumentType.aadhaar =>
        state.identity.copyWith(aadhaar: empty(DocumentType.aadhaar)),
      DocumentType.pan => state.identity.copyWith(pan: empty(DocumentType.pan)),
      DocumentType.profilePhoto =>
        state.identity.copyWith(profilePhoto: empty(DocumentType.profilePhoto)),
      _ => state.identity,
    };
    emit(state.copyWith(identity: identity));
  }
}
