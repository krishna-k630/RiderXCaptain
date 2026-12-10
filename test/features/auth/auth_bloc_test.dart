import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ridex_captain/core/config/app_config.dart';
import 'package:ridex_captain/core/errors/failures.dart';
import 'package:ridex_captain/core/usecases/usecase.dart';
import 'package:ridex_captain/features/auth/domain/entities/auth_session.dart';
import 'package:ridex_captain/features/auth/domain/entities/driver.dart';
import 'package:ridex_captain/features/auth/domain/repositories/auth_repository.dart';
import 'package:ridex_captain/features/auth/domain/usecases/logout.dart';
import 'package:ridex_captain/features/auth/domain/usecases/restore_session.dart';
import 'package:ridex_captain/features/auth/domain/usecases/send_otp.dart';
import 'package:ridex_captain/features/auth/domain/usecases/verify_otp.dart';
import 'package:ridex_captain/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ridex_captain/services/realtime/delivery_location_tracker.dart';

class _MockRestoreSession extends Mock implements RestoreSession {}

class _MockSendOtp extends Mock implements SendOtp {}

class _MockVerifyOtp extends Mock implements VerifyOtp {}

class _MockLogout extends Mock implements Logout {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockDeliveryLocationTracker extends Mock
    implements DeliveryLocationTracker {}

void main() {
  late _MockRestoreSession restoreSession;
  late _MockSendOtp sendOtp;
  late _MockVerifyOtp verifyOtp;
  late _MockLogout logout;
  late _MockAuthRepository authRepository;
  late _MockDeliveryLocationTracker deliveryLocationTracker;

  final session = AuthSession(
    accessToken: 'token',
    refreshToken: 'refresh',
    issuedAt: DateTime.utc(2026, 1, 1),
    driver: const Driver(
      id: 'd1',
      mobileNumber: '+919876543210',
      fullName: 'Demo Captain',
      approvalStatus: ApprovalStatus.approved,
    ),
  );

  setUpAll(() {
    registerFallbackValue(const SendOtpParams(mobileNumber: '9876543210'));
    registerFallbackValue(
      const VerifyOtpParams(mobileNumber: '9876543210', otp: '123456'),
    );
  });

  setUp(() {
    restoreSession = _MockRestoreSession();
    sendOtp = _MockSendOtp();
    verifyOtp = _MockVerifyOtp();
    logout = _MockLogout();
    authRepository = _MockAuthRepository();
    deliveryLocationTracker = _MockDeliveryLocationTracker();
    when(
      () => deliveryLocationTracker.stop(
        disconnectSocket: any(named: 'disconnectSocket'),
      ),
    ).thenAnswer((_) async {});
    when(() => deliveryLocationTracker.stop()).thenAnswer((_) async {});
  });

  AuthBloc buildBloc() => AuthBloc(
        restoreSession: restoreSession,
        sendOtp: sendOtp,
        verifyOtp: verifyOtp,
        logout: logout,
        authRepository: authRepository,
        deliveryLocationTracker: deliveryLocationTracker,
      );

  group('AuthBloc', () {
    blocTest<AuthBloc, AuthState>(
      'restores authenticated session',
      build: () {
        when(() => restoreSession()).thenAnswer((_) async => Success(session));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthStarted()),
      expect: () => [
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.authenticated)
            .having((s) => s.session, 'session', session),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'sends OTP for valid mobile',
      build: () {
        when(() => sendOtp(any())).thenAnswer((_) async => const Success(null));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthMobileSubmitted('9876543210')),
      expect: () => [
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.authenticating),
        isA<AuthState>().having(
          (s) => s.resendSecondsRemaining,
          'resend',
          AppConfig.otpResendCooldown.inSeconds,
        ),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.otpSent)
            .having((s) => s.mobileNumber, 'mobile', '9876543210'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'rejects invalid mobile',
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthMobileSubmitted('123')),
      expect: () => [
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.failure)
            .having((s) => s.message, 'message', isNotNull),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'verifies demo OTP and authenticates',
      build: () {
        when(() => verifyOtp(any())).thenAnswer((_) async => Success(session));
        return buildBloc();
      },
      seed: () => const AuthState(
        status: AuthStatus.otpSent,
        mobileNumber: '9876543210',
      ),
      act: (bloc) => bloc.add(const AuthOtpSubmitted('123456')),
      expect: () => [
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.authenticating),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.authenticated),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'surfaces auth failure from verify OTP',
      build: () {
        when(() => verifyOtp(any())).thenAnswer(
          (_) async => const Error(AuthFailure('Incorrect OTP')),
        );
        return buildBloc();
      },
      seed: () => const AuthState(
        status: AuthStatus.otpSent,
        mobileNumber: '9876543210',
      ),
      act: (bloc) => bloc.add(const AuthOtpSubmitted('000000')),
      expect: () => [
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.authenticating),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.failure)
            .having((s) => s.message, 'message', 'Incorrect OTP'),
      ],
    );
  });
}
