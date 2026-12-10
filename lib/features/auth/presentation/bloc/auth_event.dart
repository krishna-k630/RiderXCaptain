part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthMobileSubmitted extends AuthEvent {
  const AuthMobileSubmitted(this.mobileNumber);

  final String mobileNumber;

  @override
  List<Object?> get props => [mobileNumber];
}

class AuthOtpSubmitted extends AuthEvent {
  const AuthOtpSubmitted(this.otp);

  final String otp;

  @override
  List<Object?> get props => [otp];
}

class AuthOtpResendRequested extends AuthEvent {
  const AuthOtpResendRequested();
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}

class AuthDriverUpdated extends AuthEvent {
  const AuthDriverUpdated(this.driver);

  final Driver driver;

  @override
  List<Object?> get props => [driver];
}
