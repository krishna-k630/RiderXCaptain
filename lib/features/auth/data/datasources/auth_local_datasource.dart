import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../services/storage/local_storage_service.dart';
import '../../../../services/storage/secure_storage_service.dart';
import '../models/auth_session_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheSession(AuthSessionModel session);
  Future<AuthSessionModel?> readSession();
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl({
    required SecureStorageService secureStorage,
    required LocalStorageService localStorage,
  })  : _secureStorage = secureStorage,
        _localStorage = localStorage;

  final SecureStorageService _secureStorage;
  final LocalStorageService _localStorage;

  @override
  Future<void> cacheSession(AuthSessionModel session) async {
    try {
      await _secureStorage.write(StorageKeys.accessToken, session.accessToken);
      await _secureStorage.write(StorageKeys.refreshToken, session.refreshToken);
      await _secureStorage.write(StorageKeys.driverId, session.driver.id);
      await _localStorage.setString(
        StorageKeys.driverSession,
        jsonEncode(session.toJson()),
      );
    } catch (_) {
      throw const CacheException('Failed to persist session');
    }
  }

  @override
  Future<AuthSessionModel?> readSession() async {
    try {
      final raw = await _localStorage.getString(StorageKeys.driverSession);
      final token = await _secureStorage.read(StorageKeys.accessToken);
      if (raw == null || token == null || token.isEmpty) {
        return null;
      }
      return AuthSessionModel.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      throw const CacheException('Failed to restore session');
    }
  }

  @override
  Future<void> clearSession() async {
    await _secureStorage.delete(StorageKeys.accessToken);
    await _secureStorage.delete(StorageKeys.refreshToken);
    await _secureStorage.delete(StorageKeys.driverId);
    await _localStorage.remove(StorageKeys.driverSession);
  }
}
