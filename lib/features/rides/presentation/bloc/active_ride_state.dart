part of 'active_ride_bloc.dart';

class ActiveRideState extends Equatable {
  const ActiveRideState({
    this.ride,
    this.route,
    this.remainingDistanceMeters = 0,
    this.remainingDuration = Duration.zero,
    this.isRouteLoading = false,
    this.routeUnavailable = false,
    this.isUpdating = false,
    this.arrivedConfirmed = false,
    this.cancelCompleted = false,
    this.errorMessage,
  });

  final ActiveRide? ride;
  final RouteInfo? route;
  final double remainingDistanceMeters;
  final Duration remainingDuration;
  final bool isRouteLoading;
  final bool routeUnavailable;
  final bool isUpdating;
  final bool arrivedConfirmed;
  final bool cancelCompleted;
  final String? errorMessage;

  bool get hasActiveRide => ride != null;

  ActiveRideState copyWith({
    ActiveRide? ride,
    RouteInfo? route,
    double? remainingDistanceMeters,
    Duration? remainingDuration,
    bool? isRouteLoading,
    bool? routeUnavailable,
    bool? isUpdating,
    bool? arrivedConfirmed,
    bool? cancelCompleted,
    String? errorMessage,
    bool clearError = false,
    bool clearRoute = false,
  }) {
    return ActiveRideState(
      ride: ride ?? this.ride,
      route: clearRoute ? null : route ?? this.route,
      remainingDistanceMeters:
          remainingDistanceMeters ?? this.remainingDistanceMeters,
      remainingDuration: remainingDuration ?? this.remainingDuration,
      isRouteLoading: isRouteLoading ?? this.isRouteLoading,
      routeUnavailable: routeUnavailable ?? this.routeUnavailable,
      isUpdating: isUpdating ?? this.isUpdating,
      arrivedConfirmed: arrivedConfirmed ?? this.arrivedConfirmed,
      cancelCompleted: cancelCompleted ?? this.cancelCompleted,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        ride,
        route,
        remainingDistanceMeters,
        remainingDuration,
        isRouteLoading,
        routeUnavailable,
        isUpdating,
        arrivedConfirmed,
        cancelCompleted,
        errorMessage,
      ];
}
