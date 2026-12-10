part of 'ride_request_bloc.dart';

enum RideRequestPhase { idle, presenting, accepting, assigned }

class RideEligibility extends Equatable {
  const RideEligibility({
    required this.isAuthenticated,
    required this.isApproved,
    required this.isOnline,
    required this.hasGpsFix,
    required this.hasLocationPermission,
    required this.hasActiveRide,
  });

  const RideEligibility.blocked()
      : isAuthenticated = false,
        isApproved = false,
        isOnline = false,
        hasGpsFix = false,
        hasLocationPermission = false,
        hasActiveRide = true;

  final bool isAuthenticated;
  final bool isApproved;
  final bool isOnline;
  final bool hasGpsFix;
  final bool hasLocationPermission;
  final bool hasActiveRide;

  bool get canReceiveRequests =>
      isAuthenticated &&
      isApproved &&
      isOnline &&
      hasGpsFix &&
      hasLocationPermission &&
      !hasActiveRide;

  RideEligibility copyWith({
    bool? isAuthenticated,
    bool? isApproved,
    bool? isOnline,
    bool? hasGpsFix,
    bool? hasLocationPermission,
    bool? hasActiveRide,
  }) {
    return RideEligibility(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isApproved: isApproved ?? this.isApproved,
      isOnline: isOnline ?? this.isOnline,
      hasGpsFix: hasGpsFix ?? this.hasGpsFix,
      hasLocationPermission:
          hasLocationPermission ?? this.hasLocationPermission,
      hasActiveRide: hasActiveRide ?? this.hasActiveRide,
    );
  }

  @override
  List<Object?> get props => [
        isAuthenticated,
        isApproved,
        isOnline,
        hasGpsFix,
        hasLocationPermission,
        hasActiveRide,
      ];
}

class RideRequestState extends Equatable {
  const RideRequestState({
    this.phase = RideRequestPhase.idle,
    this.current,
    this.remaining = Duration.zero,
    this.pickupRoute,
    this.tripRoute,
    this.routeUnavailable = false,
    this.assignedRide,
    this.driverId,
    this.vehicleCategory,
    this.eligibility = const RideEligibility.blocked(),
    this.errorMessage,
    this.statusMessage,
  });

  final RideRequestPhase phase;
  final RideRequest? current;
  final Duration remaining;
  final RouteInfo? pickupRoute;
  final RouteInfo? tripRoute;
  final bool routeUnavailable;
  final ActiveRide? assignedRide;
  final String? driverId;
  final VehicleCategory? vehicleCategory;
  final RideEligibility eligibility;
  final String? errorMessage;
  final String? statusMessage;

  bool get hasIncoming => current != null;

  double get countdownProgress {
    final total = AppConfig.rideRequestTimeout;
    if (current == null) return 0;
    return current!.remainingFraction(totalTimeout: total);
  }

  RideRequestState copyWith({
    RideRequestPhase? phase,
    RideRequest? current,
    Duration? remaining,
    RouteInfo? pickupRoute,
    RouteInfo? tripRoute,
    bool? routeUnavailable,
    ActiveRide? assignedRide,
    String? driverId,
    VehicleCategory? vehicleCategory,
    RideEligibility? eligibility,
    String? errorMessage,
    String? statusMessage,
    bool clearCurrent = false,
    bool clearRoute = false,
    bool clearAssigned = false,
    bool clearError = false,
    bool clearStatusMessage = false,
  }) {
    return RideRequestState(
      phase: phase ?? this.phase,
      current: clearCurrent ? null : current ?? this.current,
      remaining: remaining ?? this.remaining,
      pickupRoute: clearRoute ? null : pickupRoute ?? this.pickupRoute,
      tripRoute: clearRoute ? null : tripRoute ?? this.tripRoute,
      routeUnavailable: routeUnavailable ?? this.routeUnavailable,
      assignedRide: clearAssigned ? null : assignedRide ?? this.assignedRide,
      driverId: driverId ?? this.driverId,
      vehicleCategory: vehicleCategory ?? this.vehicleCategory,
      eligibility: eligibility ?? this.eligibility,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      statusMessage:
          clearStatusMessage ? null : statusMessage ?? this.statusMessage,
    );
  }

  @override
  List<Object?> get props => [
        phase,
        current,
        remaining,
        pickupRoute,
        tripRoute,
        routeUnavailable,
        assignedRide,
        driverId,
        vehicleCategory,
        eligibility,
        errorMessage,
        statusMessage,
      ];
}
