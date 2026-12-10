import 'package:equatable/equatable.dart';

import 'registration_enums.dart';

class DocumentAttachment extends Equatable {
  const DocumentAttachment({
    required this.type,
    this.localPath,
    this.demoAssetKey,
    this.fileName,
    this.status = DocumentSlotStatus.empty,
    this.errorMessage,
    this.uploadedAt,
  });

  final DocumentType type;
  final String? localPath;
  final String? demoAssetKey;
  final String? fileName;
  final DocumentSlotStatus status;
  final String? errorMessage;
  final DateTime? uploadedAt;

  bool get hasFile =>
      (localPath != null && localPath!.isNotEmpty) ||
      (demoAssetKey != null && demoAssetKey!.isNotEmpty);

  DocumentAttachment copyWith({
    DocumentType? type,
    String? localPath,
    String? demoAssetKey,
    String? fileName,
    DocumentSlotStatus? status,
    String? errorMessage,
    DateTime? uploadedAt,
    bool clearFile = false,
    bool clearError = false,
  }) {
    return DocumentAttachment(
      type: type ?? this.type,
      localPath: clearFile ? null : localPath ?? this.localPath,
      demoAssetKey: clearFile ? null : demoAssetKey ?? this.demoAssetKey,
      fileName: clearFile ? null : fileName ?? this.fileName,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      uploadedAt: clearFile ? null : uploadedAt ?? this.uploadedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'localPath': localPath,
        'demoAssetKey': demoAssetKey,
        'fileName': fileName,
        'status': status.name,
        'errorMessage': errorMessage,
        'uploadedAt': uploadedAt?.toIso8601String(),
      };

  factory DocumentAttachment.fromJson(Map<String, dynamic> json) {
    return DocumentAttachment(
      type: DocumentType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DocumentType.aadhaar,
      ),
      localPath: json['localPath'] as String?,
      demoAssetKey: json['demoAssetKey'] as String?,
      fileName: json['fileName'] as String?,
      status: DocumentSlotStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DocumentSlotStatus.empty,
      ),
      errorMessage: json['errorMessage'] as String?,
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.tryParse(json['uploadedAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        type,
        localPath,
        demoAssetKey,
        fileName,
        status,
        errorMessage,
        uploadedAt,
      ];
}
