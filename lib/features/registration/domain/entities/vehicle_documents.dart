import 'package:equatable/equatable.dart';

import 'document_attachment.dart';
import 'registration_enums.dart';

class VehicleDocumentItem extends Equatable {
  const VehicleDocumentItem({
    required this.type,
    this.documentNumber = '',
    this.issueDate,
    this.expiryDate,
    this.attachment = const DocumentAttachment(type: DocumentType.rc),
    this.required = true,
  });

  final DocumentType type;
  final String documentNumber;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final DocumentAttachment attachment;
  final bool required;

  bool get isExpired =>
      expiryDate != null && expiryDate!.isBefore(DateTime.now());

  bool get isComplete =>
      !required ||
      (documentNumber.trim().isNotEmpty &&
          attachment.hasFile &&
          !isExpired);

  VehicleDocumentItem copyWith({
    DocumentType? type,
    String? documentNumber,
    DateTime? issueDate,
    DateTime? expiryDate,
    DocumentAttachment? attachment,
    bool? required,
  }) {
    return VehicleDocumentItem(
      type: type ?? this.type,
      documentNumber: documentNumber ?? this.documentNumber,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      attachment: attachment ?? this.attachment,
      required: required ?? this.required,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'documentNumber': documentNumber,
        'issueDate': issueDate?.toIso8601String(),
        'expiryDate': expiryDate?.toIso8601String(),
        'attachment': attachment.toJson(),
        'required': required,
      };

  factory VehicleDocumentItem.fromJson(Map<String, dynamic> json) {
    final type = DocumentType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => DocumentType.rc,
    );
    return VehicleDocumentItem(
      type: type,
      documentNumber: json['documentNumber'] as String? ?? '',
      issueDate: json['issueDate'] != null
          ? DateTime.tryParse(json['issueDate'] as String)
          : null,
      expiryDate: json['expiryDate'] != null
          ? DateTime.tryParse(json['expiryDate'] as String)
          : null,
      attachment: json['attachment'] != null
          ? DocumentAttachment.fromJson(
              json['attachment'] as Map<String, dynamic>,
            )
          : DocumentAttachment(type: type),
      required: json['required'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props =>
      [type, documentNumber, issueDate, expiryDate, attachment, required];
}

class VehicleDocuments extends Equatable {
  const VehicleDocuments({this.items = const []});

  final List<VehicleDocumentItem> items;

  bool get isComplete =>
      items.isNotEmpty &&
      items.where((e) => e.required).every((e) => e.isComplete);

  List<VehicleDocumentItem> get expiredRequired =>
      items.where((e) => e.required && e.isExpired).toList();

  VehicleDocuments copyWith({List<VehicleDocumentItem>? items}) {
    return VehicleDocuments(items: items ?? this.items);
  }

  VehicleDocuments upsert(VehicleDocumentItem item) {
    final next = [...items];
    final index = next.indexWhere((e) => e.type == item.type);
    if (index >= 0) {
      next[index] = item;
    } else {
      next.add(item);
    }
    return VehicleDocuments(items: next);
  }

  Map<String, dynamic> toJson() => {
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory VehicleDocuments.fromJson(Map<String, dynamic> json) {
    return VehicleDocuments(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => VehicleDocumentItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Builds required document set for a vehicle category.
  factory VehicleDocuments.forCategory(VehicleCategory? category) {
    if (category == null) return const VehicleDocuments();
    final items = <VehicleDocumentItem>[
      const VehicleDocumentItem(
        type: DocumentType.rc,
        attachment: DocumentAttachment(type: DocumentType.rc),
      ),
      const VehicleDocumentItem(
        type: DocumentType.insurance,
        attachment: DocumentAttachment(type: DocumentType.insurance),
      ),
      const VehicleDocumentItem(
        type: DocumentType.puc,
        attachment: DocumentAttachment(type: DocumentType.puc),
      ),
    ];
    if (category.requiresPermit) {
      items.add(
        const VehicleDocumentItem(
          type: DocumentType.permit,
          attachment: DocumentAttachment(type: DocumentType.permit),
        ),
      );
    }
    if (category.requiresFitness) {
      items.add(
        const VehicleDocumentItem(
          type: DocumentType.fitness,
          attachment: DocumentAttachment(type: DocumentType.fitness),
        ),
      );
    }
    return VehicleDocuments(items: items);
  }

  @override
  List<Object?> get props => [items];
}
