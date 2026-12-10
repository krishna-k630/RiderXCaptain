import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/validators.dart';
import '../../../../services/realtime/delivery_location_tracker.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/driver.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/restore_session.dart';
import '../../domain/usecases/send_otp.dart';
import '../../domain/usecases/verify_otp.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required RestoreSession restoreSession,
    required SendOtp sendOtp,
    required VerifyOtp verifyOtp,
    required Logout logout,
    required AuthRepository authRepository,
    required DeliveryLocationTracker deliveryLocationTracker,
  })  : _restoreSession = restoreSession,
        _sendOtp = sendOtp,
        _verifyOtp = verifyOtp,
        _logout = logout,
        _authRepository = authRepository,
        _deliveryLocationTracker = deliveryLocationTracker,
        super(AuthState(isDemoAuth: AppConfig.isDemoAuthEnabled)) {
    on<AuthStarted>(_onStarted);
    on<AuthMobileSubmitted>(_onMobileSubmitted);
    on<AuthOtpSubmitted>(_onOtpSubmitted);
    on<AuthOtpResendRequested>(_onResendRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthErrorCleared>(_onErrorCleared);
    on<AuthDriverUpdated>(_onDriverUpdated);
    on<_AuthResendTicked>(_onResendTicked);
  }

  final RestoreSession _restoreSession;
  final SendOtp _sendOtp;
  final VerifyOtp _verifyOtp;
  final Logout _logout;
  final AuthRepository _authRepository;
  final DeliveryLocationTracker _deliveryLocationTracker;

  Timer? _resendTimer;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final result = await _restoreSession();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          message: failure.message,
        ),
      ),
      (session) {
        if (session == null) {
          emit(state.copyWith(status: AuthStatus.unauthenticated));
        } else {
          emit(
            state.copyWith(
              status: AuthStatus.authenticated,
              session: session,
              mobileNumber: session.driver.mobileNumber,
              clearMessage: true,
            ),
          );
        }
      },
    );
  }

  Future<void> _onMobileSubmitted(
    AuthMobileSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final validationError = Validators.mobileNumber(event.mobileNumber);
    if (validationError != null) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: validationError,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: AuthStatus.authenticating,
        mobileNumber: event.mobileNumber.trim(),
        clearMessage: true,
      ),
    );

    final result = await _sendOtp(
      SendOtpParams(mobileNumber: event.mobileNumber.trim()),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        _startResendCountdown(emit);
        emit(
          state.copyWith(
            status: AuthStatus.otpSent,
            message: AppConfig.isDemoAuthEnabled
                ? 'Demo OTP sent. Use ${AppConfig.demoOtp}.'
                : 'OTP sent successfully.',
          ),
        );
      },
    );
  }

  Future<void> _onOtpSubmitted(
    AuthOtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final validationError = Validators.otp(event.otp);
    if (validationError != null) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: validationError,
        ),
      );
      return;
    }

    if (state.mobileNumber.isEmpty) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: 'Mobile number missing. Go back and try again.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: AuthStatus.authenticating,
        clearMessage: true,
      ),
    );

    final result = await _verifyOtp(
      VerifyOtpParams(
        mobileNumber: state.mobileNumber,
        otp: event.otp.trim(),
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: failure.message,
        ),
      ),
      (session) {
        _resendTimer?.cancel();
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            session: session,
            resendSecondsRemaining: 0,
            clearMessage: true,
          ),
        );
      },
    );
  }

  Future<void> _onResendRequested(
    AuthOtpResendRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!state.canResendOtp || state.mobileNumber.isEmpty) return;

    emit(
      state.copyWith(
        status: AuthStatus.authenticating,
        clearMessage: true,
      ),
    );

    final result = await _sendOtp(
      SendOtpParams(mobileNumber: state.mobileNumber),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        _startResendCountdown(emit);
        emit(
          state.copyWith(
            status: AuthStatus.otpSent,
            message: 'OTP resent successfully.',
          ),
        );
      },
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    _resendTimer?.cancel();
    await _deliveryLocationTracker.stop();
    await _logout();
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearSession: true,
        mobileNumber: '',
        resendSecondsRemaining: 0,
        clearMessage: true,
      ),
    );
  }

  void _onErrorCleared(AuthErrorCleared event, Emitter<AuthState> emit) {
    emit(state.copyWith(clearMessage: true, status: AuthStatus.unauthenticated));
  }

  Future<void> _onDriverUpdated(
    AuthDriverUpdated event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _authRepository.updateDriver(event.driver);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: failure.message,
        ),
      ),
      (session) => emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          session: session,
          clearMessage: true,
        ),
      ),
    );
  }

  void _onResendTicked(_AuthResendTicked event, Emitter<AuthState> emit) {
    final next = state.resendSecondsRemaining - 1;
    emit(state.copyWith(resendSecondsRemaining: next < 0 ? 0 : next));
  }

  void _startResendCountdown(Emitter<AuthState> emit) {
    _resendTimer?.cancel();
    emit(
      state.copyWith(
        resendSecondsRemaining: AppConfig.otpResendCooldown.inSeconds,
      ),
    );
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (state.resendSecondsRemaining <= 1) {
        timer.cancel();
        add(const _AuthResendTicked());
        return;
      }
      add(const _AuthResendTicked());
    });
  }

  @override
  Future<void> close() {
    _resendTimer?.cancel();
    return super.close();
  }
}

class _AuthResendTicked extends AuthEvent {
  const _AuthResendTicked();
}
