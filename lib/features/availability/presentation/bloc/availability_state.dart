part of 'availability_bloc.dart';

class AvailabilityState extends Equatable {
  const AvailabilityState({
    this.status = CaptainAvailabilityStatus.offline,
    this.driver,
    this.onlineDuration = Duration.zero,
    this.permission = LocationPermissionPhase.unknown,
    this.errorMessage,
    this.isDemoLocal = true,
  });

  final CaptainAvailabilityStatus status;
  final Driver? driver;
  final Duration onlineDuration;
  final LocationPermissionPhase permission;
  final String? errorMessage;
  final bool isDemoLocal;

  bool get isOnline => status == CaptainAvailabilityStatus.online;

  AvailabilityState copyWith({
    CaptainAvailabilityStatus? status,
    Driver? driver,
    Duration? onlineDuration,
    LocationPermissionPhase? permission,
    String? errorMessage,
    bool? isDemoLocal,
    bool clearError = false,
  }) {
    return AvailabilityState(
      status: status ?? this.status,
      driver: driver ?? this.driver,
      onlineDuration: onlineDuration ?? this.onlineDuration,
      permission: permission ?? this.permission,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isDemoLocal: isDemoLocal ?? this.isDemoLocal,
    );
  }

  @override
  List<Object?> get props => [
        status,
        driver,
        onlineDuration,
        permission,
        errorMessage,
        isDemoLocal,
      ];
}
