import '../../domain/entities/driver.dart';

class DriverModel extends Driver {
  const DriverModel({
    required super.id,
    required super.mobileNumber,
    super.fullName,
    super.email,
    super.profilePhotoUrl,
    super.rating,
    super.approvalStatus,
    super.isNewDriver,
    super.applicationReference,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: json['id'] as String,
      mobileNumber: json['mobileNumber'] as String,
      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
      profilePhotoUrl: json['profilePhotoUrl'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      approvalStatus: ApprovalStatus.values.firstWhere(
        (e) => e.name == json['approvalStatus'],
        orElse: () => ApprovalStatus.notStarted,
      ),
      isNewDriver: json['isNewDriver'] as bool? ?? false,
      applicationReference: json['applicationReference'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mobileNumber': mobileNumber,
      'fullName': fullName,
      'email': email,
      'profilePhotoUrl': profilePhotoUrl,
      'rating': rating,
      'approvalStatus': approvalStatus.name,
      'isNewDriver': isNewDriver,
      'applicationReference': applicationReference,
    };
  }

  factory DriverModel.fromEntity(Driver driver) {
    return DriverModel(
      id: driver.id,
      mobileNumber: driver.mobileNumber,
      fullName: driver.fullName,
      email: driver.email,
      profilePhotoUrl: driver.profilePhotoUrl,
      rating: driver.rating,
      approvalStatus: driver.approvalStatus,
      isNewDriver: driver.isNewDriver,
      applicationReference: driver.applicationReference,
    );
  }
}
