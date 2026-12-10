import 'package:equatable/equatable.dart';

import 'ride_enums.dart';
import 'ride_status.dart';

class RideCustomerPreview extends Equatable {
  const RideCustomerPreview({
    required this.id,
    required this.name,
    this.profileImageUrl,
    this.rating,
  });

  final String id;
  final String name;
  final String? profileImageUrl;
  final double? rating;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'profileImageUrl': profileImageUrl,
        'rating': rating,
      };

  factory RideCustomerPreview.fromJson(Map<String, dynamic> json) {
    return RideCustomerPreview(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Customer',
      profileImageUrl: json['profileImageUrl'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props => [id, name, profileImageUrl, rating];
}

class RideRequest extends Equatable {
  const RideRequest({
    required this.id,
    required this.customer,
    required this.pickupAddress,
    required this.pickup,
    required this.destinationAddress,
    required this.destination,
    required this.vehicleCategory,
    required this.distanceToPickupMeters,
    required this.estimatedTripDistanceMeters,
    required this.estimatedTripDuration,
    required this.estimatedCaptainEarningsInr,
    required this.estimatedTotalFareInr,
    required this.paymentMethod,
    required this.createdAt,
    required this.expiresAt,
    required this.status,
    this.stops = const [],
  });

  final String id;
  final RideCustomerPreview customer;
  final String pickupAddress;
  final GeoPoint pickup;
  final String destinationAddress;
  final GeoPoint destination;
  final List<RideStop> stops;
  final RideVehicleCategory vehicleCategory;
  final double distanceToPickupMeters;
  final double estimatedTripDistanceMeters;
  final Duration estimatedTripDuration;
  final double estimatedCaptainEarningsInr;
  final double estimatedTotalFareInr;
  final RidePaymentMethod paymentMethod;
  final DateTime createdAt;
  final DateTime expiresAt;
  final RideStatus status;

  bool get isExpired => DateTime.now().toUtc().isAfter(expiresAt.toUtc());

  Duration remainingTime([DateTime? now]) {
    final end = expiresAt.toUtc();
    final current = (now ?? DateTime.now()).toUtc();
    final left = end.difference(current);
    return left.isNegative ? Duration.zero : left;
  }

  double remainingFraction({required Duration totalTimeout, DateTime? now}) {
    if (totalTimeout.inMilliseconds <= 0) return 0;
    final left = remainingTime(now).inMilliseconds;
    return (left / totalTimeout.inMilliseconds).clamp(0.0, 1.0);
  }

  RideRequest copyWith({
    RideStatus? status,
    double? distanceToPickupMeters,
  }) {
    return RideRequest(
      id: id,
      customer: customer,
      pickupAddress: pickupAddress,
      pickup: pickup,
      destinationAddress: destinationAddress,
      destination: destination,
      stops: stops,
      vehicleCategory: vehicleCategory,
      distanceToPickupMeters:
          distanceToPickupMeters ?? this.distanceToPickupMeters,
      estimatedTripDistanceMeters: estimatedTripDistanceMeters,
      estimatedTripDuration: estimatedTripDuration,
      estimatedCaptainEarningsInr: estimatedCaptainEarningsInr,
      estimatedTotalFareInr: estimatedTotalFareInr,
      paymentMethod: paymentMethod,
      createdAt: createdAt,
      expiresAt: expiresAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'customer': customer.toJson(),
        'pickupAddress': pickupAddress,
        'pickup': pickup.toJson(),
        'destinationAddress': destinationAddress,
        'destination': destination.toJson(),
        'stops': stops.map((s) => s.toJson()).toList(),
        'vehicleCategory': vehicleCategory.name,
        'distanceToPickupMeters': distanceToPickupMeters,
        'estimatedTripDistanceMeters': estimatedTripDistanceMeters,
        'estimatedTripDurationSeconds': estimatedTripDuration.inSeconds,
        'estimatedCaptainEarningsInr': estimatedCaptainEarningsInr,
        'estimatedTotalFareInr': estimatedTotalFareInr,
        'paymentMethod': paymentMethod.name,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'expiresAt': expiresAt.toUtc().toIso8601String(),
        'status': status.name,
      };

  factory RideRequest.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    if (id.isEmpty) {
      throw FormatException('RideRequest.id is required');
    }
    final pickup = GeoPoint.fromJson(
      Map<String, dynamic>.from(json['pickup'] as Map),
    );
    final destination = GeoPoint.fromJson(
      Map<String, dynamic>.from(json['destination'] as Map),
    );
    if (!pickup.isValid || !destination.isValid) {
      throw FormatException('RideRequest coordinates are invalid');
    }

    final createdAt = DateTime.parse(json['createdAt'] as String).toUtc();
    final expiresAt = DateTime.parse(json['expiresAt'] as String).toUtc();
    if (!expiresAt.isAfter(createdAt)) {
      throw FormatException('RideRequest.expiresAt must be after createdAt');
    }

    final stopsJson = json['stops'] as List<dynamic>? ?? const [];

    return RideRequest(
      id: id,
      customer: RideCustomerPreview.fromJson(
        Map<String, dynamic>.from(json['customer'] as Map? ?? {}),
      ),
      pickupAddress: json['pickupAddress'] as String? ?? '',
      pickup: pickup,
      destinationAddress: json['destinationAddress'] as String? ?? '',
      destination: destination,
      stops: stopsJson
          .map((e) => RideStop.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      vehicleCategory: RideVehicleCategoryX.fromName(
        json['vehicleCategory'] as String?,
      ),
      distanceToPickupMeters:
          (json['distanceToPickupMeters'] as num?)?.toDouble() ?? 0,
      estimatedTripDistanceMeters:
          (json['estimatedTripDistanceMeters'] as num?)?.toDouble() ?? 0,
      estimatedTripDuration: Duration(
        seconds: (json['estimatedTripDurationSeconds'] as num?)?.toInt() ?? 0,
      ),
      estimatedCaptainEarningsInr:
          (json['estimatedCaptainEarningsInr'] as num?)?.toDouble() ?? 0,
      estimatedTotalFareInr:
          (json['estimatedTotalFareInr'] as num?)?.toDouble() ?? 0,
      paymentMethod: RidePaymentMethodX.fromName(
        json['paymentMethod'] as String?,
      ),
      createdAt: createdAt,
      expiresAt: expiresAt,
      status: RideStatusX.fromName(json['status'] as String?),
    );
  }

  @override
  List<Object?> get props => [
        id,
        customer,
        pickupAddress,
        pickup,
        destinationAddress,
        destination,
        stops,
        vehicleCategory,
        distanceToPickupMeters,
        estimatedTripDistanceMeters,
        estimatedTripDuration,
        estimatedCaptainEarningsInr,
        estimatedTotalFareInr,
        paymentMethod,
        createdAt,
        expiresAt,
        status,
      ];
}
