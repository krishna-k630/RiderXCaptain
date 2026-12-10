import 'package:equatable/equatable.dart';

import 'registration_enums.dart';

class PersonalInfo extends Equatable {
  const PersonalInfo({
    this.fullName = '',
    this.mobileNumber = '',
    this.email = '',
    this.dateOfBirth,
    this.gender,
    this.address = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.emergencyContact = '',
    this.profilePhotoPath,
    this.profilePhotoDemoKey,
  });

  final String fullName;
  final String mobileNumber;
  final String email;
  final DateTime? dateOfBirth;
  final Gender? gender;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String emergencyContact;
  final String? profilePhotoPath;
  final String? profilePhotoDemoKey;

  bool get isComplete =>
      fullName.trim().isNotEmpty &&
      mobileNumber.trim().isNotEmpty &&
      email.trim().isNotEmpty &&
      dateOfBirth != null &&
      address.trim().isNotEmpty &&
      city.trim().isNotEmpty &&
      state.trim().isNotEmpty &&
      pincode.trim().length == 6 &&
      emergencyContact.trim().length == 10 &&
      (profilePhotoPath != null || profilePhotoDemoKey != null);

  PersonalInfo copyWith({
    String? fullName,
    String? mobileNumber,
    String? email,
    DateTime? dateOfBirth,
    Gender? gender,
    String? address,
    String? city,
    String? state,
    String? pincode,
    String? emergencyContact,
    String? profilePhotoPath,
    String? profilePhotoDemoKey,
    bool clearPhoto = false,
  }) {
    return PersonalInfo(
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      profilePhotoPath:
          clearPhoto ? null : profilePhotoPath ?? this.profilePhotoPath,
      profilePhotoDemoKey:
          clearPhoto ? null : profilePhotoDemoKey ?? this.profilePhotoDemoKey,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'mobileNumber': mobileNumber,
        'email': email,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'gender': gender?.name,
        'address': address,
        'city': city,
        'state': state,
        'pincode': pincode,
        'emergencyContact': emergencyContact,
        'profilePhotoPath': profilePhotoPath,
        'profilePhotoDemoKey': profilePhotoDemoKey,
      };

  factory PersonalInfo.fromJson(Map<String, dynamic> json) {
    return PersonalInfo(
      fullName: json['fullName'] as String? ?? '',
      mobileNumber: json['mobileNumber'] as String? ?? '',
      email: json['email'] as String? ?? '',
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.tryParse(json['dateOfBirth'] as String)
          : null,
      gender: json['gender'] != null
          ? Gender.values.firstWhere(
              (e) => e.name == json['gender'],
              orElse: () => Gender.preferNotToSay,
            )
          : null,
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      emergencyContact: json['emergencyContact'] as String? ?? '',
      profilePhotoPath: json['profilePhotoPath'] as String?,
      profilePhotoDemoKey: json['profilePhotoDemoKey'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        fullName,
        mobileNumber,
        email,
        dateOfBirth,
        gender,
        address,
        city,
        state,
        pincode,
        emergencyContact,
        profilePhotoPath,
        profilePhotoDemoKey,
      ];
}
