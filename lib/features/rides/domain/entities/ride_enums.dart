import 'package:equatable/equatable.dart';

import '../../../registration/domain/entities/registration_enums.dart';

enum RidePaymentMethod { cash, upi, wallet }

extension RidePaymentMethodX on RidePaymentMethod {
  String get label => switch (this) {
        RidePaymentMethod.cash => 'Cash',
        RidePaymentMethod.upi => 'UPI',
        RidePaymentMethod.wallet => 'Wallet',
      };

  static RidePaymentMethod fromName(String? raw) {
    return RidePaymentMethod.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => RidePaymentMethod.cash,
    );
  }
}

/// Request-facing vehicle buckets (Bike / Auto / Cab).
enum RideVehicleCategory { bike, auto, cab }

extension RideVehicleCategoryX on RideVehicleCategory {
  String get label => switch (this) {
        RideVehicleCategory.bike => 'Bike',
        RideVehicleCategory.auto => 'Auto',
        RideVehicleCategory.cab => 'Cab',
      };

  bool matchesCaptain(VehicleCategory? captainCategory) {
    if (captainCategory == null) return true;
    return switch (this) {
      RideVehicleCategory.bike => captainCategory == VehicleCategory.bike,
      RideVehicleCategory.auto => captainCategory == VehicleCategory.auto,
      RideVehicleCategory.cab =>
        captainCategory == VehicleCategory.miniCab ||
            captainCategory == VehicleCategory.sedan ||
            captainCategory == VehicleCategory.suv,
    };
  }

  static RideVehicleCategory fromName(String? raw) {
    final normalized = (raw ?? '').toLowerCase();
    if (normalized == 'auto') return RideVehicleCategory.auto;
    if (normalized == 'cab' ||
        normalized == 'minicab' ||
        normalized == 'sedan' ||
        normalized == 'suv') {
      return RideVehicleCategory.cab;
    }
    return RideVehicleCategory.bike;
  }

  static RideVehicleCategory fromCaptain(VehicleCategory? category) {
    return switch (category) {
      VehicleCategory.auto => RideVehicleCategory.auto,
      VehicleCategory.miniCab ||
      VehicleCategory.sedan ||
      VehicleCategory.suv =>
        RideVehicleCategory.cab,
      _ => RideVehicleCategory.bike,
    };
  }
}

class GeoPoint extends Equatable {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  bool get isValid =>
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180 &&
      !(latitude == 0 && longitude == 0);

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
      };

  factory GeoPoint.fromJson(Map<String, dynamic> json) {
    return GeoPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [latitude, longitude];
}

class RideStop extends Equatable {
  const RideStop({
    required this.address,
    required this.location,
    this.label,
  });

  final String address;
  final GeoPoint location;
  final String? label;

  Map<String, dynamic> toJson() => {
        'address': address,
        'location': location.toJson(),
        'label': label,
      };

  factory RideStop.fromJson(Map<String, dynamic> json) {
    return RideStop(
      address: json['address'] as String? ?? '',
      location: GeoPoint.fromJson(
        Map<String, dynamic>.from(json['location'] as Map),
      ),
      label: json['label'] as String?,
    );
  }

  @override
  List<Object?> get props => [address, location, label];
}
