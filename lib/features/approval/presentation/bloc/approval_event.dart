part of 'approval_bloc.dart';

sealed class ApprovalEvent extends Equatable {
  const ApprovalEvent();

  @override
  List<Object?> get props => [];
}

class ApprovalStarted extends ApprovalEvent {
  const ApprovalStarted(this.driverId);

  final String driverId;

  @override
  List<Object?> get props => [driverId];
}

class ApprovalRefreshed extends ApprovalEvent {
  const ApprovalRefreshed({this.driverId});

  final String? driverId;

  @override
  List<Object?> get props => [driverId];
}

class ApprovalDemoStatusRequested extends ApprovalEvent {
  const ApprovalDemoStatusRequested(
    this.status, {
    this.rejectionReasons = const [],
  });

  final ApprovalStatus status;
  final List<String> rejectionReasons;

  @override
  List<Object?> get props => [status, rejectionReasons];
}

class ApprovalResubmitRequested extends ApprovalEvent {
  const ApprovalResubmitRequested();
}
