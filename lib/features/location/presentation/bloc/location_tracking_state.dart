part of 'location_tracking_bloc.dart';

class LocationTrackingState extends Equatable {
  const LocationTrackingState({
    this.sample,
    this.address,
    this.addressWarning,
    this.isTracking = false,
    this.mode = LocationTrackingMode.offline,
    this.driverId,
    this.vehicleCategory,
    this.errorMessage,
  });

  final CaptainLocationSample? sample;
  final String? address;
  final String? addressWarning;
  final bool isTracking;
  final LocationTrackingMode mode;
  final String? driverId;
  final VehicleCategory? vehicleCategory;
  final String? errorMessage;

  LocationTrackingState copyWith({
    CaptainLocationSample? sample,
    String? address,
    String? addressWarning,
    bool? isTracking,
    LocationTrackingMode? mode,
    String? driverId,
    VehicleCategory? vehicleCategory,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LocationTrackingState(
      sample: sample ?? this.sample,
      address: address ?? this.address,
      addressWarning: addressWarning,
      isTracking: isTracking ?? this.isTracking,
      mode: mode ?? this.mode,
      driverId: driverId ?? this.driverId,
      vehicleCategory: vehicleCategory ?? this.vehicleCategory,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        sample,
        address,
        addressWarning,
        isTracking,
        mode,
        driverId,
        vehicleCategory,
        errorMessage,
      ];
}
