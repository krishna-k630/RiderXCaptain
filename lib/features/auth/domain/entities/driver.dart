import 'package:equatable/equatable.dart';

enum ApprovalStatus {
  notStarted,
  registrationIncomplete,
  submitted,
  underReview,
  documentsPending,
  approved,
  rejected,
  resubmissionRequired,
  suspended,
}

extension ApprovalStatusX on ApprovalStatus {
  String get label => switch (this) {
        ApprovalStatus.notStarted => 'Not started',
        ApprovalStatus.registrationIncomplete => 'Registration incomplete',
        ApprovalStatus.submitted => 'Submitted',
        ApprovalStatus.underReview => 'Under review',
        ApprovalStatus.documentsPending => 'Documents pending',
        ApprovalStatus.approved => 'Approved',
        ApprovalStatus.rejected => 'Rejected',
        ApprovalStatus.resubmissionRequired => 'Resubmission required',
        ApprovalStatus.suspended => 'Suspended',
      };

  bool get isApproved => this == ApprovalStatus.approved;

  bool get canGoOnline => this == ApprovalStatus.approved;

  bool get needsRegistration =>
      this == ApprovalStatus.notStarted ||
      this == ApprovalStatus.registrationIncomplete;

  bool get isPendingReview =>
      this == ApprovalStatus.submitted ||
      this == ApprovalStatus.underReview ||
      this == ApprovalStatus.documentsPending;

  bool get needsCorrection =>
      this == ApprovalStatus.rejected ||
      this == ApprovalStatus.resubmissionRequired;

  bool get isRestricted => this == ApprovalStatus.suspended;
}

class Driver extends Equatable {
  const Driver({
    required this.id,
    required this.mobileNumber,
    this.fullName,
    this.email,
    this.profilePhotoUrl,
    this.rating = 0,
    this.approvalStatus = ApprovalStatus.notStarted,
    this.isNewDriver = false,
    this.applicationReference,
  });

  final String id;
  final String mobileNumber;
  final String? fullName;
  final String? email;
  final String? profilePhotoUrl;
  final double rating;
  final ApprovalStatus approvalStatus;
  final bool isNewDriver;
  final String? applicationReference;

  bool get isApproved => approvalStatus.isApproved;

  String get displayName {
    if (fullName != null && fullName!.trim().isNotEmpty) {
      return fullName!;
    }
    return 'Captain';
  }

  Driver copyWith({
    String? id,
    String? mobileNumber,
    String? fullName,
    String? email,
    String? profilePhotoUrl,
    double? rating,
    ApprovalStatus? approvalStatus,
    bool? isNewDriver,
    String? applicationReference,
  }) {
    return Driver(
      id: id ?? this.id,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      rating: rating ?? this.rating,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      isNewDriver: isNewDriver ?? this.isNewDriver,
      applicationReference: applicationReference ?? this.applicationReference,
    );
  }

  @override
  List<Object?> get props => [
        id,
        mobileNumber,
        fullName,
        email,
        profilePhotoUrl,
        rating,
        approvalStatus,
        isNewDriver,
        applicationReference,
      ];
}
