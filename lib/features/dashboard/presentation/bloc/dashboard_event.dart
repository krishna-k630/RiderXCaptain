part of 'dashboard_bloc.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();
  @override
  List<Object?> get props => [];
}

class DashboardStarted extends DashboardEvent {
  const DashboardStarted({
    required this.driver,
    this.onlineDuration = Duration.zero,
  });

  final Driver driver;
  final Duration onlineDuration;

  @override
  List<Object?> get props => [driver, onlineDuration];
}

class DashboardRefreshed extends DashboardEvent {
  const DashboardRefreshed({this.onlineDuration = Duration.zero});
  final Duration onlineDuration;
  @override
  List<Object?> get props => [onlineDuration];
}
