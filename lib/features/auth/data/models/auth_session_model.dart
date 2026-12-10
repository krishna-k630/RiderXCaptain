import '../../domain/entities/auth_session.dart';
import 'driver_model.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.accessToken,
    required super.refreshToken,
    required DriverModel super.driver,
    required super.issuedAt,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      driver: DriverModel.fromJson(json['driver'] as Map<String, dynamic>),
      issuedAt: DateTime.parse(json['issuedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'driver': DriverModel.fromEntity(driver).toJson(),
      'issuedAt': issuedAt.toIso8601String(),
    };
  }
}
