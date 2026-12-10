part of 'auth_bloc.dart';

enum AuthStatus {
  unknown,
  unauthenticated,
  otpSent,
  authenticating,
  authenticated,
  failure,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.session,
    this.mobileNumber = '',
    this.message,
    this.resendSecondsRemaining = 0,
    this.isDemoAuth = false,
  });

  final AuthStatus status;
  final AuthSession? session;
  final String mobileNumber;
  final String? message;
  final int resendSecondsRemaining;
  final bool isDemoAuth;

  bool get canResendOtp => resendSecondsRemaining <= 0;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    String? mobileNumber,
    String? message,
    int? resendSecondsRemaining,
    bool? isDemoAuth,
    bool clearSession = false,
    bool clearMessage = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : session ?? this.session,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      message: clearMessage ? null : message ?? this.message,
      resendSecondsRemaining:
          resendSecondsRemaining ?? this.resendSecondsRemaining,
      isDemoAuth: isDemoAuth ?? this.isDemoAuth,
    );
  }

  @override
  List<Object?> get props => [
        status,
        session,
        mobileNumber,
        message,
        resendSecondsRemaining,
        isDemoAuth,
      ];
}
