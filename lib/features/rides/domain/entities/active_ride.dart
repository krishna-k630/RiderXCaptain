import 'package:equatable/equatable.dart';

import 'ride_enums.dart';
import 'ride_request.dart';
import 'ride_status.dart';

/// Assigned ride — customer contact is only available after assignment.
class ActiveRide extends Equatable {
  const ActiveRide({
    required this.id,
    required this.customer,
    required this.customerPhone,
    required this.pickupAddress,
    required this.pickup,
    required this.destinationAddress,
    required this.destination,
    required this.vehicleCategory,
    required this.estimatedCaptainEarningsInr,
    required this.estimatedTotalFareInr,
    required this.paymentMethod,
    required this.status,
    required this.assignedAt,
    this.stops = const [],
    this.estimatedTripDistanceMeters = 0,
    this.estimatedTripDuration = Duration.zero,
  });

  final String id;
  final RideCustomerPreview customer;
  final String customerPhone;
  final String pickupAddress;
  final GeoPoint pickup;
  final String destinationAddress;
  final GeoPoint destination;
  final List<RideStop> stops;
  final RideVehicleCategory vehicleCategory;
  final double estimatedTripDistanceMeters;
  final Duration estimatedTripDuration;
  final double estimatedCaptainEarningsInr;
  final double estimatedTotalFareInr;
  final RidePaymentMethod paymentMethod;
  final RideStatus status;
  final DateTime assignedAt;

  ActiveRide copyWith({RideStatus? status}) {
    return ActiveRide(
      id: id,
      customer: customer,
      customerPhone: customerPhone,
      pickupAddress: pickupAddress,
      pickup: pickup,
      destinationAddress: destinationAddress,
      destination: destination,
      stops: stops,
      vehicleCategory: vehicleCategory,
      estimatedTripDistanceMeters: estimatedTripDistanceMeters,
      estimatedTripDuration: estimatedTripDuration,
      estimatedCaptainEarningsInr: estimatedCaptainEarningsInr,
      estimatedTotalFareInr: estimatedTotalFareInr,
      paymentMethod: paymentMethod,
      status: status ?? this.status,
      assignedAt: assignedAt,
    );
  }

  factory ActiveRide.fromRequest({
    required RideRequest request,
    required String customerPhone,
    required RideStatus status,
    DateTime? assignedAt,
  }) {
    return ActiveRide(
      id: request.id,
      customer: request.customer,
      customerPhone: customerPhone,
      pickupAddress: request.pickupAddress,
      pickup: request.pickup,
      destinationAddress: request.destinationAddress,
      destination: request.destination,
      stops: request.stops,
      vehicleCategory: request.vehicleCategory,
      estimatedTripDistanceMeters: request.estimatedTripDistanceMeters,
      estimatedTripDuration: request.estimatedTripDuration,
      estimatedCaptainEarningsInr: request.estimatedCaptainEarningsInr,
      estimatedTotalFareInr: request.estimatedTotalFareInr,
      paymentMethod: request.paymentMethod,
      status: status,
      assignedAt: assignedAt ?? DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'customer': customer.toJson(),
        'customerPhone': customerPhone,
        'pickupAddress': pickupAddress,
        'pickup': pickup.toJson(),
        'destinationAddress': destinationAddress,
        'destination': destination.toJson(),
        'stops': stops.map((s) => s.toJson()).toList(),
        'vehicleCategory': vehicleCategory.name,
        'estimatedTripDistanceMeters': estimatedTripDistanceMeters,
        'estimatedTripDurationSeconds': estimatedTripDuration.inSeconds,
        'estimatedCaptainEarningsInr': estimatedCaptainEarningsInr,
        'estimatedTotalFareInr': estimatedTotalFareInr,
        'paymentMethod': paymentMethod.name,
        'status': status.name,
        'assignedAt': assignedAt.toUtc().toIso8601String(),
      };

  factory ActiveRide.fromJson(Map<String, dynamic> json) {
    final stopsJson = json['stops'] as List<dynamic>? ?? const [];
    return ActiveRide(
      id: json['id'] as String,
      customer: RideCustomerPreview.fromJson(
        Map<String, dynamic>.from(json['customer'] as Map),
      ),
      customerPhone: json['customerPhone'] as String? ?? '',
      pickupAddress: json['pickupAddress'] as String? ?? '',
      pickup: GeoPoint.fromJson(
        Map<String, dynamic>.from(json['pickup'] as Map),
      ),
      destinationAddress: json['destinationAddress'] as String? ?? '',
      destination: GeoPoint.fromJson(
        Map<String, dynamic>.from(json['destination'] as Map),
      ),
      stops: stopsJson
          .map((e) => RideStop.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      vehicleCategory: RideVehicleCategoryX.fromName(
        json['vehicleCategory'] as String?,
      ),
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
      status: RideStatusX.fromName(json['status'] as String?),
      assignedAt: DateTime.parse(json['assignedAt'] as String).toUtc(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        customer,
        customerPhone,
        pickupAddress,
        pickup,
        destinationAddress,
        destination,
        stops,
        vehicleCategory,
        estimatedTripDistanceMeters,
        estimatedTripDuration,
        estimatedCaptainEarningsInr,
        estimatedTotalFareInr,
        paymentMethod,
        status,
        assignedAt,
      ];
}
