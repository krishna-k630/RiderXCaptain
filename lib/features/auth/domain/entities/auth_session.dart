import 'package:equatable/equatable.dart';

import 'driver.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.driver,
    required this.issuedAt,
  });

  final String accessToken;
  final String refreshToken;
  final Driver driver;
  final DateTime issuedAt;

  @override
  List<Object?> get props => [accessToken, refreshToken, driver, issuedAt];
}
