import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/entities/personal_info.dart';
import '../../domain/entities/registration_enums.dart';

class PersonalInformationState extends Equatable {
  const PersonalInformationState({this.info = const PersonalInfo()});

  final PersonalInfo info;

  PersonalInformationState copyWith({PersonalInfo? info}) =>
      PersonalInformationState(info: info ?? this.info);

  @override
  List<Object?> get props => [info];
}

class PersonalInformationCubit extends Cubit<PersonalInformationState> {
  PersonalInformationCubit(PersonalInfo initial)
      : super(PersonalInformationState(info: initial));

  void update(PersonalInfo info) => emit(state.copyWith(info: info));

  String? validate() {
    final info = state.info;
    return Validators.requiredField(info.fullName, field: 'Full name') ??
        Validators.email(info.email) ??
        Validators.dateRequired(info.dateOfBirth, field: 'Date of birth') ??
        Validators.requiredField(info.address, field: 'Address') ??
        Validators.requiredField(info.city, field: 'City') ??
        Validators.requiredField(info.state, field: 'State') ??
        Validators.pincode(info.pincode) ??
        Validators.mobileNumber(info.emergencyContact) ??
        ((info.profilePhotoPath == null && info.profilePhotoDemoKey == null)
            ? 'Add a profile photo'
            : null);
  }

  void setGender(Gender? gender) =>
      update(state.info.copyWith(gender: gender));
}
