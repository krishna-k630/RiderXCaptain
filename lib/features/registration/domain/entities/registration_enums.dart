enum RegistrationStep {
  personalInfo,
  identity,
  drivingLicence,
  vehicleInfo,
  vehicleDocuments,
  bankDetails,
  review,
}

extension RegistrationStepX on RegistrationStep {
  int get index => RegistrationStep.values.indexOf(this);

  String get title => switch (this) {
        RegistrationStep.personalInfo => 'Personal information',
        RegistrationStep.identity => 'Identity verification',
        RegistrationStep.drivingLicence => 'Driving licence',
        RegistrationStep.vehicleInfo => 'Vehicle information',
        RegistrationStep.vehicleDocuments => 'Vehicle documents',
        RegistrationStep.bankDetails => 'Bank details',
        RegistrationStep.review => 'Review & submit',
      };

  String get shortTitle => switch (this) {
        RegistrationStep.personalInfo => 'Personal',
        RegistrationStep.identity => 'Identity',
        RegistrationStep.drivingLicence => 'Licence',
        RegistrationStep.vehicleInfo => 'Vehicle',
        RegistrationStep.vehicleDocuments => 'Docs',
        RegistrationStep.bankDetails => 'Bank',
        RegistrationStep.review => 'Review',
      };

  RegistrationStep? get previous {
    final i = index;
    if (i <= 0) return null;
    return RegistrationStep.values[i - 1];
  }

  RegistrationStep? get next {
    final i = index;
    if (i >= RegistrationStep.values.length - 1) return null;
    return RegistrationStep.values[i + 1];
  }
}

enum Gender { male, female, other, preferNotToSay }

enum DocumentSlotStatus {
  empty,
  uploading,
  uploaded,
  verified,
  rejected,
  error,
}

enum VehicleCategory {
  bike,
  auto,
  miniCab,
  sedan,
  suv,
}

extension VehicleCategoryX on VehicleCategory {
  String get label => switch (this) {
        VehicleCategory.bike => 'Bike',
        VehicleCategory.auto => 'Auto',
        VehicleCategory.miniCab => 'Mini Cab',
        VehicleCategory.sedan => 'Sedan',
        VehicleCategory.suv => 'SUV',
      };

  int get defaultCapacity => switch (this) {
        VehicleCategory.bike => 1,
        VehicleCategory.auto => 3,
        VehicleCategory.miniCab => 4,
        VehicleCategory.sedan => 4,
        VehicleCategory.suv => 6,
      };

  bool get requiresPermit =>
      this == VehicleCategory.auto ||
      this == VehicleCategory.miniCab ||
      this == VehicleCategory.sedan ||
      this == VehicleCategory.suv;

  bool get requiresFitness =>
      this != VehicleCategory.bike;
}

enum FuelType { petrol, diesel, cng, electric, hybrid }

enum DocumentType {
  aadhaar,
  pan,
  profilePhoto,
  licenceFront,
  licenceBack,
  rc,
  insurance,
  puc,
  permit,
  fitness,
  vehiclePhoto,
}
