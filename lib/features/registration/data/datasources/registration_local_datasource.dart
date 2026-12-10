import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../services/storage/local_storage_service.dart';
import '../../../../services/storage/secure_storage_service.dart';
import '../../domain/entities/bank_details.dart';
import '../../domain/entities/registration_draft.dart';

abstract class RegistrationLocalDataSource {
  Future<RegistrationDraft?> readDraft(String driverId);
  Future<void> writeDraft(RegistrationDraft draft);
  Future<void> clearDraft(String driverId);
}

class RegistrationLocalDataSourceImpl implements RegistrationLocalDataSource {
  RegistrationLocalDataSourceImpl({
    required LocalStorageService localStorage,
    required SecureStorageService secureStorage,
  })  : _local = localStorage,
        _secure = secureStorage;

  final LocalStorageService _local;
  final SecureStorageService _secure;

  String _draftKey(String driverId) =>
      '${StorageKeys.registrationDraft}_$driverId';

  String _bankKey(String driverId) =>
      '${StorageKeys.registrationBankSecure}_$driverId';

  @override
  Future<RegistrationDraft?> readDraft(String driverId) async {
    try {
      final raw = await _local.getString(_draftKey(driverId));
      if (raw == null || raw.isEmpty) return null;

      BankDetails? secureBank;
      final bankRaw = await _secure.read(_bankKey(driverId));
      if (bankRaw != null && bankRaw.isNotEmpty) {
        secureBank = BankDetails.fromSecureJson(
          jsonDecode(bankRaw) as Map<String, dynamic>,
        );
      }

      return RegistrationDraft.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
        secureBank: secureBank,
      );
    } catch (_) {
      throw const CacheException('Failed to restore registration draft');
    }
  }

  @override
  Future<void> writeDraft(RegistrationDraft draft) async {
    try {
      // Public draft never stores full bank account numbers.
      await _local.setString(
        _draftKey(draft.driverId),
        jsonEncode(draft.toPublicJson()),
      );
      // Sensitive bank fields only in secure storage (demo drafts).
      if (draft.bankDetails.accountNumber.isNotEmpty) {
        await _secure.write(
          _bankKey(draft.driverId),
          jsonEncode(draft.toSecureBankJson()),
        );
      }
    } catch (_) {
      throw const CacheException('Failed to save registration draft');
    }
  }

  @override
  Future<void> clearDraft(String driverId) async {
    await _local.remove(_draftKey(driverId));
    await _secure.delete(_bankKey(driverId));
  }
}
