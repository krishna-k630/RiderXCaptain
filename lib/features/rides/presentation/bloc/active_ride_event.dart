part of 'active_ride_bloc.dart';

sealed class ActiveRideEvent extends Equatable {
  const ActiveRideEvent();

  @override
  List<Object?> get props => [];
}

class ActiveRideAssigned extends ActiveRideEvent {
  const ActiveRideAssigned(this.ride);

  final ActiveRide ride;

  @override
  List<Object?> get props => [ride];
}

class ActiveRideRestoreRequested extends ActiveRideEvent {
  const ActiveRideRestoreRequested();
}

class ActiveRideRouteRefreshRequested extends ActiveRideEvent {
  const ActiveRideRouteRefreshRequested({this.force = false});

  final bool force;

  @override
  List<Object?> get props => [force];
}

class ActiveRideArrivedPressed extends ActiveRideEvent {
  const ActiveRideArrivedPressed();
}

class ActiveRideCancelPressed extends ActiveRideEvent {
  const ActiveRideCancelPressed({this.reason = 'captain_cancelled'});

  final String reason;

  @override
  List<Object?> get props => [reason];
}

class ActiveRideCleared extends ActiveRideEvent {
  const ActiveRideCleared();
}
