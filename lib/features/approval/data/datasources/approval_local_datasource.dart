import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../services/storage/local_storage_service.dart';
import '../../domain/entities/approval_application.dart';
import '../approval_helpers.dart';

abstract class ApprovalLocalDataSource {
  Future<ApprovalApplication?> read(String driverId);
  Future<void> write(ApprovalApplication application);
  Future<void> clear(String driverId);
}

class ApprovalLocalDataSourceImpl implements ApprovalLocalDataSource {
  ApprovalLocalDataSourceImpl(this._local);

  final LocalStorageService _local;

  String _key(String driverId) => '${StorageKeys.approvalApplication}_$driverId';

  @override
  Future<ApprovalApplication?> read(String driverId) async {
    try {
      final raw = await _local.getString(_key(driverId));
      if (raw == null) return null;
      final parsed = ApprovalApplication.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      return parsed.copyWith(
        timeline: buildTimeline(parsed.status),
        documents:
            parsed.documents.isEmpty ? defaultDocuments() : parsed.documents,
      );
    } catch (_) {
      throw const CacheException('Failed to read approval status');
    }
  }

  @override
  Future<void> write(ApprovalApplication application) async {
    try {
      await _local.setString(
        _key(application.driverId),
        jsonEncode(application.toJson()),
      );
    } catch (_) {
      throw const CacheException('Failed to save approval status');
    }
  }

  @override
  Future<void> clear(String driverId) async {
    await _local.remove(_key(driverId));
  }
}
