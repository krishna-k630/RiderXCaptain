part of 'registration_bloc.dart';

enum RegistrationStatus {
  initial,
  loading,
  ready,
  saving,
  submitting,
  submitted,
  failure,
}

class RegistrationState extends Equatable {
  const RegistrationState({
    this.status = RegistrationStatus.initial,
    this.draft,
    this.message,
    this.isSubmitting = false,
  });

  final RegistrationStatus status;
  final RegistrationDraft? draft;
  final String? message;
  final bool isSubmitting;

  RegistrationStep get currentStep =>
      draft?.currentStep ?? RegistrationStep.personalInfo;

  double get progress => draft?.completionFraction ?? 0;

  RegistrationState copyWith({
    RegistrationStatus? status,
    RegistrationDraft? draft,
    String? message,
    bool? isSubmitting,
    bool clearMessage = false,
  }) {
    return RegistrationState(
      status: status ?? this.status,
      draft: draft ?? this.draft,
      message: clearMessage ? null : message ?? this.message,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [status, draft, message, isSubmitting];
}
