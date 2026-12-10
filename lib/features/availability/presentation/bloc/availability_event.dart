part of 'availability_bloc.dart';

sealed class AvailabilityEvent extends Equatable {
  const AvailabilityEvent();
  @override
  List<Object?> get props => [];
}

class AvailabilityHydrated extends AvailabilityEvent {
  const AvailabilityHydrated(this.driver);
  final Driver driver;
  @override
  List<Object?> get props => [driver];
}

class AvailabilityGoOnlineRequested extends AvailabilityEvent {
  const AvailabilityGoOnlineRequested({this.driver, this.accessToken});
  final Driver? driver;
  final String? accessToken;
  @override
  List<Object?> get props => [driver, accessToken];
}

class AvailabilityGoOfflineRequested extends AvailabilityEvent {
  const AvailabilityGoOfflineRequested();
}

class AvailabilityTick extends AvailabilityEvent {
  const AvailabilityTick();
}

class AvailabilityPermissionsRechecked extends AvailabilityEvent {
  const AvailabilityPermissionsRechecked();
}

/// Sync busy / onRide engagement from the ride layer.
class AvailabilityEngagementChanged extends AvailabilityEvent {
  const AvailabilityEngagementChanged(this.status);

  final CaptainAvailabilityStatus status;

  @override
  List<Object?> get props => [status];
}
