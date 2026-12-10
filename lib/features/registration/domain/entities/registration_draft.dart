import 'package:equatable/equatable.dart';

import '../../../auth/domain/entities/driver.dart';
import 'bank_details.dart';
import 'driving_licence_info.dart';
import 'identity_documents.dart';
import 'personal_info.dart';
import 'registration_enums.dart';
import 'vehicle_documents.dart';
import 'vehicle_info.dart';

class RegistrationDraft extends Equatable {
  const RegistrationDraft({
    required this.driverId,
    this.currentStep = RegistrationStep.personalInfo,
    this.personalInfo = const PersonalInfo(),
    this.identity = const IdentityDocuments(),
    this.licence = const DrivingLicenceInfo(),
    this.vehicle = const VehicleInfo(),
    this.vehicleDocuments = const VehicleDocuments(),
    this.bankDetails = const BankDetails(),
    this.termsAccepted = false,
    this.accuracyConfirmed = false,
    this.applicationReference,
    this.submittedAt,
    this.approvalStatus = ApprovalStatus.notStarted,
    this.updatedAt,
  });

  final String driverId;
  final RegistrationStep currentStep;
  final PersonalInfo personalInfo;
  final IdentityDocuments identity;
  final DrivingLicenceInfo licence;
  final VehicleInfo vehicle;
  final VehicleDocuments vehicleDocuments;
  final BankDetails bankDetails;
  final bool termsAccepted;
  final bool accuracyConfirmed;
  final String? applicationReference;
  final DateTime? submittedAt;
  final ApprovalStatus approvalStatus;
  final DateTime? updatedAt;

  bool get canSubmit =>
      personalInfo.isComplete &&
      identity.isComplete &&
      licence.isComplete &&
      vehicle.isComplete &&
      vehicleDocuments.isComplete &&
      bankDetails.isComplete &&
      termsAccepted &&
      accuracyConfirmed;

  double get completionFraction {
    final checks = [
      personalInfo.isComplete,
      identity.isComplete,
      licence.isComplete,
      vehicle.isComplete,
      vehicleDocuments.isComplete,
      bankDetails.isComplete,
      termsAccepted && accuracyConfirmed,
    ];
    final done = checks.where((e) => e).length;
    return done / checks.length;
  }

  int get completionPercent => (completionFraction * 100).round();

  RegistrationDraft copyWith({
    String? driverId,
    RegistrationStep? currentStep,
    PersonalInfo? personalInfo,
    IdentityDocuments? identity,
    DrivingLicenceInfo? licence,
    VehicleInfo? vehicle,
    VehicleDocuments? vehicleDocuments,
    BankDetails? bankDetails,
    bool? termsAccepted,
    bool? accuracyConfirmed,
    String? applicationReference,
    DateTime? submittedAt,
    ApprovalStatus? approvalStatus,
    DateTime? updatedAt,
  }) {
    return RegistrationDraft(
      driverId: driverId ?? this.driverId,
      currentStep: currentStep ?? this.currentStep,
      personalInfo: personalInfo ?? this.personalInfo,
      identity: identity ?? this.identity,
      licence: licence ?? this.licence,
      vehicle: vehicle ?? this.vehicle,
      vehicleDocuments: vehicleDocuments ?? this.vehicleDocuments,
      bankDetails: bankDetails ?? this.bankDetails,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      accuracyConfirmed: accuracyConfirmed ?? this.accuracyConfirmed,
      applicationReference: applicationReference ?? this.applicationReference,
      submittedAt: submittedAt ?? this.submittedAt,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toPublicJson() => {
        'driverId': driverId,
        'currentStep': currentStep.name,
        'personalInfo': personalInfo.toJson(),
        'identity': identity.toJson(),
        'licence': licence.toJson(),
        'vehicle': vehicle.toJson(),
        'vehicleDocuments': vehicleDocuments.toJson(),
        'bankDetails': bankDetails.toPublicJson(),
        'termsAccepted': termsAccepted,
        'accuracyConfirmed': accuracyConfirmed,
        'applicationReference': applicationReference,
        'submittedAt': submittedAt?.toIso8601String(),
        'approvalStatus': approvalStatus.name,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  Map<String, dynamic> toSecureBankJson() => bankDetails.toSecureJson();

  factory RegistrationDraft.fromJson(
    Map<String, dynamic> json, {
    BankDetails? secureBank,
  }) {
    return RegistrationDraft(
      driverId: json['driverId'] as String? ?? '',
      currentStep: RegistrationStep.values.firstWhere(
        (e) => e.name == json['currentStep'],
        orElse: () => RegistrationStep.personalInfo,
      ),
      personalInfo: json['personalInfo'] != null
          ? PersonalInfo.fromJson(json['personalInfo'] as Map<String, dynamic>)
          : const PersonalInfo(),
      identity: json['identity'] != null
          ? IdentityDocuments.fromJson(
              json['identity'] as Map<String, dynamic>,
            )
          : const IdentityDocuments(),
      licence: json['licence'] != null
          ? DrivingLicenceInfo.fromJson(
              json['licence'] as Map<String, dynamic>,
            )
          : const DrivingLicenceInfo(),
      vehicle: json['vehicle'] != null
          ? VehicleInfo.fromJson(json['vehicle'] as Map<String, dynamic>)
          : const VehicleInfo(),
      vehicleDocuments: json['vehicleDocuments'] != null
          ? VehicleDocuments.fromJson(
              json['vehicleDocuments'] as Map<String, dynamic>,
            )
          : const VehicleDocuments(),
      bankDetails: secureBank ??
          (json['bankDetails'] != null
              ? BankDetails.fromPublicJson(
                  json['bankDetails'] as Map<String, dynamic>,
                )
              : const BankDetails()),
      termsAccepted: json['termsAccepted'] as bool? ?? false,
      accuracyConfirmed: json['accuracyConfirmed'] as bool? ?? false,
      applicationReference: json['applicationReference'] as String?,
      submittedAt: json['submittedAt'] != null
          ? DateTime.tryParse(json['submittedAt'] as String)
          : null,
      approvalStatus: ApprovalStatus.values.firstWhere(
        (e) => e.name == json['approvalStatus'],
        orElse: () => ApprovalStatus.notStarted,
      ),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        driverId,
        currentStep,
        personalInfo,
        identity,
        licence,
        vehicle,
        vehicleDocuments,
        bankDetails,
        termsAccepted,
        accuracyConfirmed,
        applicationReference,
        submittedAt,
        approvalStatus,
        updatedAt,
      ];
}
