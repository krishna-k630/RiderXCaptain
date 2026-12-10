import 'package:equatable/equatable.dart';

import 'document_attachment.dart';
import 'registration_enums.dart';

class IdentityDocuments extends Equatable {
  const IdentityDocuments({
    this.aadhaarNumber = '',
    this.panNumber = '',
    this.aadhaar = const DocumentAttachment(type: DocumentType.aadhaar),
    this.pan = const DocumentAttachment(type: DocumentType.pan),
    this.profilePhoto = const DocumentAttachment(type: DocumentType.profilePhoto),
  });

  final String aadhaarNumber;
  final String panNumber;
  final DocumentAttachment aadhaar;
  final DocumentAttachment pan;
  final DocumentAttachment profilePhoto;

  bool get isComplete =>
      aadhaarNumber.trim().length >= 4 &&
      panNumber.trim().length == 10 &&
      aadhaar.hasFile &&
      pan.hasFile &&
      profilePhoto.hasFile;

  IdentityDocuments copyWith({
    String? aadhaarNumber,
    String? panNumber,
    DocumentAttachment? aadhaar,
    DocumentAttachment? pan,
    DocumentAttachment? profilePhoto,
  }) {
    return IdentityDocuments(
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      panNumber: panNumber ?? this.panNumber,
      aadhaar: aadhaar ?? this.aadhaar,
      pan: pan ?? this.pan,
      profilePhoto: profilePhoto ?? this.profilePhoto,
    );
  }

  Map<String, dynamic> toJson() => {
        'aadhaarNumber': aadhaarNumber,
        'panNumber': panNumber,
        'aadhaar': aadhaar.toJson(),
        'pan': pan.toJson(),
        'profilePhoto': profilePhoto.toJson(),
      };

  factory IdentityDocuments.fromJson(Map<String, dynamic> json) {
    return IdentityDocuments(
      aadhaarNumber: json['aadhaarNumber'] as String? ?? '',
      panNumber: json['panNumber'] as String? ?? '',
      aadhaar: json['aadhaar'] != null
          ? DocumentAttachment.fromJson(json['aadhaar'] as Map<String, dynamic>)
          : const DocumentAttachment(type: DocumentType.aadhaar),
      pan: json['pan'] != null
          ? DocumentAttachment.fromJson(json['pan'] as Map<String, dynamic>)
          : const DocumentAttachment(type: DocumentType.pan),
      profilePhoto: json['profilePhoto'] != null
          ? DocumentAttachment.fromJson(
              json['profilePhoto'] as Map<String, dynamic>,
            )
          : const DocumentAttachment(type: DocumentType.profilePhoto),
    );
  }

  @override
  List<Object?> get props =>
      [aadhaarNumber, panNumber, aadhaar, pan, profilePhoto];
}
