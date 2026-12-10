import 'package:equatable/equatable.dart';

import 'document_attachment.dart';
import 'registration_enums.dart';

class VehicleInfo extends Equatable {
  const VehicleInfo({
    this.category,
    this.manufacturer = '',
    this.model = '',
    this.registrationNumber = '',
    this.manufacturingYear,
    this.colour = '',
    this.fuelType,
    this.passengerCapacity,
    this.photos = const [],
  });

  final VehicleCategory? category;
  final String manufacturer;
  final String model;
  final String registrationNumber;
  final int? manufacturingYear;
  final String colour;
  final FuelType? fuelType;
  final int? passengerCapacity;
  final List<DocumentAttachment> photos;

  bool get isComplete =>
      category != null &&
      manufacturer.trim().isNotEmpty &&
      model.trim().isNotEmpty &&
      registrationNumber.trim().length >= 6 &&
      manufacturingYear != null &&
      colour.trim().isNotEmpty &&
      fuelType != null &&
      (passengerCapacity ?? 0) > 0 &&
      photos.any((p) => p.hasFile);

  VehicleInfo copyWith({
    VehicleCategory? category,
    String? manufacturer,
    String? model,
    String? registrationNumber,
    int? manufacturingYear,
    String? colour,
    FuelType? fuelType,
    int? passengerCapacity,
    List<DocumentAttachment>? photos,
  }) {
    return VehicleInfo(
      category: category ?? this.category,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      manufacturingYear: manufacturingYear ?? this.manufacturingYear,
      colour: colour ?? this.colour,
      fuelType: fuelType ?? this.fuelType,
      passengerCapacity: passengerCapacity ?? this.passengerCapacity,
      photos: photos ?? this.photos,
    );
  }

  Map<String, dynamic> toJson() => {
        'category': category?.name,
        'manufacturer': manufacturer,
        'model': model,
        'registrationNumber': registrationNumber,
        'manufacturingYear': manufacturingYear,
        'colour': colour,
        'fuelType': fuelType?.name,
        'passengerCapacity': passengerCapacity,
        'photos': photos.map((e) => e.toJson()).toList(),
      };

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      category: json['category'] != null
          ? VehicleCategory.values.firstWhere(
              (e) => e.name == json['category'],
              orElse: () => VehicleCategory.bike,
            )
          : null,
      manufacturer: json['manufacturer'] as String? ?? '',
      model: json['model'] as String? ?? '',
      registrationNumber: json['registrationNumber'] as String? ?? '',
      manufacturingYear: json['manufacturingYear'] as int?,
      colour: json['colour'] as String? ?? '',
      fuelType: json['fuelType'] != null
          ? FuelType.values.firstWhere(
              (e) => e.name == json['fuelType'],
              orElse: () => FuelType.petrol,
            )
          : null,
      passengerCapacity: json['passengerCapacity'] as int?,
      photos: (json['photos'] as List<dynamic>? ?? [])
          .map((e) => DocumentAttachment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        category,
        manufacturer,
        model,
        registrationNumber,
        manufacturingYear,
        colour,
        fuelType,
        passengerCapacity,
        photos,
      ];
}
