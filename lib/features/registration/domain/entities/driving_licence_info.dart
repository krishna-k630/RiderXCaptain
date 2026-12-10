import 'package:equatable/equatable.dart';

import 'document_attachment.dart';
import 'registration_enums.dart';

class DrivingLicenceInfo extends Equatable {
  const DrivingLicenceInfo({
    this.licenceNumber = '',
    this.holderName = '',
    this.issueDate,
    this.expiryDate,
    this.front = const DocumentAttachment(type: DocumentType.licenceFront),
    this.back = const DocumentAttachment(type: DocumentType.licenceBack),
  });

  final String licenceNumber;
  final String holderName;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final DocumentAttachment front;
  final DocumentAttachment back;

  bool get isExpired =>
      expiryDate != null && expiryDate!.isBefore(DateTime.now());

  bool get isComplete =>
      licenceNumber.trim().length >= 8 &&
      holderName.trim().isNotEmpty &&
      issueDate != null &&
      expiryDate != null &&
      !isExpired &&
      front.hasFile &&
      back.hasFile;

  DrivingLicenceInfo copyWith({
    String? licenceNumber,
    String? holderName,
    DateTime? issueDate,
    DateTime? expiryDate,
    DocumentAttachment? front,
    DocumentAttachment? back,
  }) {
    return DrivingLicenceInfo(
      licenceNumber: licenceNumber ?? this.licenceNumber,
      holderName: holderName ?? this.holderName,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      front: front ?? this.front,
      back: back ?? this.back,
    );
  }

  Map<String, dynamic> toJson() => {
        'licenceNumber': licenceNumber,
        'holderName': holderName,
        'issueDate': issueDate?.toIso8601String(),
        'expiryDate': expiryDate?.toIso8601String(),
        'front': front.toJson(),
        'back': back.toJson(),
      };

  factory DrivingLicenceInfo.fromJson(Map<String, dynamic> json) {
    return DrivingLicenceInfo(
      licenceNumber: json['licenceNumber'] as String? ?? '',
      holderName: json['holderName'] as String? ?? '',
      issueDate: json['issueDate'] != null
          ? DateTime.tryParse(json['issueDate'] as String)
          : null,
      expiryDate: json['expiryDate'] != null
          ? DateTime.tryParse(json['expiryDate'] as String)
          : null,
      front: json['front'] != null
          ? DocumentAttachment.fromJson(json['front'] as Map<String, dynamic>)
          : const DocumentAttachment(type: DocumentType.licenceFront),
      back: json['back'] != null
          ? DocumentAttachment.fromJson(json['back'] as Map<String, dynamic>)
          : const DocumentAttachment(type: DocumentType.licenceBack),
    );
  }

  @override
  List<Object?> get props =>
      [licenceNumber, holderName, issueDate, expiryDate, front, back];
}
