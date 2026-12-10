import '../../../../core/usecases/usecase.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../entities/active_ride.dart';
import '../entities/ride_request.dart';

enum RideRequestSignalType {
  incoming,
  cancelledByCustomer,
  withdrawn,
  assignedToOther,
}

class RideRequestSignal {
  const RideRequestSignal({
    required this.type,
    required this.rideId,
    this.request,
    this.message,
  });

  final RideRequestSignalType type;
  final String rideId;
  final RideRequest? request;
  final String? message;
}

abstract class RideRequestRepository {
  Stream<RideRequestSignal> get signals;

  Future<void> startListening({
    required String driverId,
    VehicleCategory? vehicleCategory,
  });

  Future<void> stopListening();

  ResultFuture<ActiveRide> accept({
    required String rideId,
    required String driverId,
  });

  ResultFuture<void> decline({
    required String rideId,
    required String driverId,
  });

  ResultFuture<ActiveRide> markArrivedAtPickup({required String rideId});

  ResultFuture<void> cancelAssigned({
    required String rideId,
    required String reason,
  });

  ResultFuture<ActiveRide?> restoreActiveRide();

  Future<void> clearActiveRide();
}
