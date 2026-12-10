part of 'location_tracking_bloc.dart';

sealed class LocationTrackingEvent extends Equatable {
  const LocationTrackingEvent();
  @override
  List<Object?> get props => [];
}

class LocationTrackingStarted extends LocationTrackingEvent {
  const LocationTrackingStarted({
    required this.driverId,
    required this.mode,
    this.vehicleCategory,
  });

  final String driverId;
  final LocationTrackingMode mode;
  final VehicleCategory? vehicleCategory;

  @override
  List<Object?> get props => [driverId, mode, vehicleCategory];
}

class LocationTrackingStopped extends LocationTrackingEvent {
  const LocationTrackingStopped();
}

class LocationRefreshRequested extends LocationTrackingEvent {
  const LocationRefreshRequested();
}

class LocationAddressRequested extends LocationTrackingEvent {
  const LocationAddressRequested({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}

class _LocationSampleReceived extends LocationTrackingEvent {
  const _LocationSampleReceived(this.sample);
  final CaptainLocationSample sample;
  @override
  List<Object?> get props => [sample];
}
