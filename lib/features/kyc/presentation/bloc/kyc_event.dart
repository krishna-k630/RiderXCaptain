part of 'kyc_bloc.dart';

sealed class KycEvent extends Equatable {
  const KycEvent();
  @override
  List<Object?> get props => [];
}

class KycAadhaarNumberChanged extends KycEvent {
  const KycAadhaarNumberChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class KycPanNumberChanged extends KycEvent {
  const KycPanNumberChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class KycDocumentUploadRequested extends KycEvent {
  const KycDocumentUploadRequested({
    required this.type,
    required this.fileName,
    this.localPath,
    this.useDemoSample = false,
  });

  final DocumentType type;
  final String fileName;
  final String? localPath;
  final bool useDemoSample;

  @override
  List<Object?> get props => [type, fileName, localPath, useDemoSample];
}

class KycDocumentRemoved extends KycEvent {
  const KycDocumentRemoved(this.type);
  final DocumentType type;
  @override
  List<Object?> get props => [type];
}
