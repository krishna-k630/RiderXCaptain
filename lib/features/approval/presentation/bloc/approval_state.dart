part of 'approval_bloc.dart';

enum ApprovalLoadStatus { initial, loading, refreshing, ready, failure }

class ApprovalState extends Equatable {
  const ApprovalState({
    this.status = ApprovalLoadStatus.initial,
    this.application,
    this.message,
    this.isDemo = false,
    this.navigateToRegistration = false,
  });

  final ApprovalLoadStatus status;
  final ApprovalApplication? application;
  final String? message;
  final bool isDemo;
  final bool navigateToRegistration;

  ApprovalState copyWith({
    ApprovalLoadStatus? status,
    ApprovalApplication? application,
    String? message,
    bool? isDemo,
    bool? navigateToRegistration,
    bool clearMessage = false,
  }) {
    return ApprovalState(
      status: status ?? this.status,
      application: application ?? this.application,
      message: clearMessage ? null : message ?? this.message,
      isDemo: isDemo ?? this.isDemo,
      navigateToRegistration:
          navigateToRegistration ?? this.navigateToRegistration,
    );
  }

  @override
  List<Object?> get props => [
        status,
        application,
        message,
        isDemo,
        navigateToRegistration,
      ];
}
