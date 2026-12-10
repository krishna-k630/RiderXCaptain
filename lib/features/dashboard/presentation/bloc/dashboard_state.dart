part of 'dashboard_bloc.dart';

enum DashboardStatus { initial, loading, ready, failure }

class DashboardState extends Equatable {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.snapshot,
    this.driver,
    this.message,
  });

  final DashboardStatus status;
  final DashboardSnapshot? snapshot;
  final Driver? driver;
  final String? message;

  DashboardState copyWith({
    DashboardStatus? status,
    DashboardSnapshot? snapshot,
    Driver? driver,
    String? message,
    bool clearMessage = false,
  }) {
    return DashboardState(
      status: status ?? this.status,
      snapshot: snapshot ?? this.snapshot,
      driver: driver ?? this.driver,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, snapshot, driver, message];
}
