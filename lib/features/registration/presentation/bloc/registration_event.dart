part of 'registration_bloc.dart';

sealed class RegistrationEvent extends Equatable {
  const RegistrationEvent();

  @override
  List<Object?> get props => [];
}

class RegistrationStarted extends RegistrationEvent {
  const RegistrationStarted({required this.driverId, required this.mobileNumber});

  final String driverId;
  final String mobileNumber;

  @override
  List<Object?> get props => [driverId, mobileNumber];
}

class RegistrationStepOpened extends RegistrationEvent {
  const RegistrationStepOpened(this.step);

  final RegistrationStep step;

  @override
  List<Object?> get props => [step];
}

class RegistrationPersonalInfoSaved extends RegistrationEvent {
  const RegistrationPersonalInfoSaved(this.info);

  final PersonalInfo info;

  @override
  List<Object?> get props => [info];
}

class RegistrationIdentitySaved extends RegistrationEvent {
  const RegistrationIdentitySaved(this.identity);

  final IdentityDocuments identity;

  @override
  List<Object?> get props => [identity];
}

class RegistrationLicenceSaved extends RegistrationEvent {
  const RegistrationLicenceSaved(this.licence);

  final DrivingLicenceInfo licence;

  @override
  List<Object?> get props => [licence];
}

class RegistrationVehicleSaved extends RegistrationEvent {
  const RegistrationVehicleSaved(this.vehicle);

  final VehicleInfo vehicle;

  @override
  List<Object?> get props => [vehicle];
}

class RegistrationVehicleDocumentsSaved extends RegistrationEvent {
  const RegistrationVehicleDocumentsSaved(this.documents);

  final VehicleDocuments documents;

  @override
  List<Object?> get props => [documents];
}

class RegistrationBankDetailsSaved extends RegistrationEvent {
  const RegistrationBankDetailsSaved(this.bankDetails);

  final BankDetails bankDetails;

  @override
  List<Object?> get props => [bankDetails];
}

class RegistrationTermsToggled extends RegistrationEvent {
  const RegistrationTermsToggled(this.accepted);

  final bool accepted;

  @override
  List<Object?> get props => [accepted];
}

class RegistrationAccuracyToggled extends RegistrationEvent {
  const RegistrationAccuracyToggled(this.confirmed);

  final bool confirmed;

  @override
  List<Object?> get props => [confirmed];
}

class RegistrationSubmitted extends RegistrationEvent {
  const RegistrationSubmitted();
}

class RegistrationDemoPrefillRequested extends RegistrationEvent {
  const RegistrationDemoPrefillRequested();
}
