import 'package:uuid/uuid.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/driver.dart';
import '../models/auth_session_model.dart';
import '../models/driver_model.dart';

abstract class AuthRemoteDataSource {
  Future<void> sendOtp({required String mobileNumber});

  Future<AuthSessionModel> verifyOtp({
    required String mobileNumber,
    required String otp,
  });
}

/// DEMO-ONLY authentication remote source.
///
/// Accepts OTP [AppConfig.demoOtp] when [AppConfig.isDemoAuthEnabled] is true.
/// Production builds must disable demo auth and replace this with a real API.
class DemoAuthRemoteDataSource implements AuthRemoteDataSource {
  DemoAuthRemoteDataSource({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;
  final Set<String> _otpIssuedFor = <String>{};

  @override
  Future<void> sendOtp({required String mobileNumber}) async {
    if (!AppConfig.isDemoAuthEnabled) {
      throw const AuthException(
        'Demo authentication is disabled. Configure a production auth API.',
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 700));
    _otpIssuedFor.add(Formatters.mobileWithCountryCode(mobileNumber));
  }

  @override
  Future<AuthSessionModel> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    if (!AppConfig.isDemoAuthEnabled) {
      throw const AuthException(
        'Demo authentication is disabled. Configure a production auth API.',
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 900));

    final normalized = Formatters.mobileWithCountryCode(mobileNumber);
    if (!_otpIssuedFor.contains(normalized)) {
      throw const AuthException('Request an OTP before verifying.');
    }

    if (otp.trim() != AppConfig.demoOtp) {
      throw const AuthException('Incorrect OTP. Use demo OTP 123456.');
    }

    // Known demo captain vs new registration path.
    final isExisting = mobileNumber.endsWith('0000') ||
        mobileNumber == '9876543210';

    final driver = DriverModel(
      id: _uuid.v4(),
      mobileNumber: normalized,
      fullName: isExisting ? 'Demo Captain' : null,
      email: isExisting ? 'captain.demo@ridex.in' : null,
      rating: isExisting ? 4.86 : 0,
      approvalStatus: isExisting
          ? ApprovalStatus.approved
          : ApprovalStatus.registrationIncomplete,
      isNewDriver: !isExisting,
    );

    return AuthSessionModel(
      accessToken: 'demo_access_${_uuid.v4()}',
      refreshToken: 'demo_refresh_${_uuid.v4()}',
      driver: driver,
      issuedAt: DateTime.now().toUtc(),
    );
  }
}
