part of 'ride_request_bloc.dart';

sealed class RideRequestEvent extends Equatable {
  const RideRequestEvent();

  @override
  List<Object?> get props => [];
}

class RideRequestListeningStarted extends RideRequestEvent {
  const RideRequestListeningStarted({
    required this.driverId,
    required this.eligibility,
    this.vehicleCategory,
  });

  final String driverId;
  final VehicleCategory? vehicleCategory;
  final RideEligibility eligibility;

  @override
  List<Object?> get props => [driverId, vehicleCategory, eligibility];
}

class RideRequestListeningStopped extends RideRequestEvent {
  const RideRequestListeningStopped();
}

class RideRequestEligibilityUpdated extends RideRequestEvent {
  const RideRequestEligibilityUpdated(this.eligibility);

  final RideEligibility eligibility;

  @override
  List<Object?> get props => [eligibility];
}

class RideRequestSignalReceived extends RideRequestEvent {
  const RideRequestSignalReceived(this.signal);

  final RideRequestSignal signal;

  @override
  List<Object?> get props => [signal.type, signal.rideId];
}

class RideRequestTick extends RideRequestEvent {
  const RideRequestTick();
}

class RideRequestAcceptPressed extends RideRequestEvent {
  const RideRequestAcceptPressed();
}

class RideRequestDeclinePressed extends RideRequestEvent {
  const RideRequestDeclinePressed();
}

class RideRequestDismissed extends RideRequestEvent {
  const RideRequestDismissed({this.reason});

  final String? reason;

  @override
  List<Object?> get props => [reason];
}
