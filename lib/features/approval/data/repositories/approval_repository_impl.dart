import '../../../../core/config/app_config.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/driver.dart';
import '../../domain/entities/approval_application.dart';
import '../../domain/repositories/approval_repository.dart';
import '../approval_helpers.dart';
import '../datasources/approval_local_datasource.dart';

class ApprovalRepositoryImpl implements ApprovalRepository {
  ApprovalRepositoryImpl(this._local);

  final ApprovalLocalDataSource _local;

  @override
  ResultFuture<ApprovalApplication> getApplication(String driverId) async {
    try {
      final existing = await _local.read(driverId);
      if (existing != null) {
        return Success(_enrich(existing));
      }
      return Success(
        ApprovalApplication(
          driverId: driverId,
          status: ApprovalStatus.registrationIncomplete,
          timeline: buildTimeline(ApprovalStatus.registrationIncomplete),
          documents: defaultDocuments(),
        ),
      );
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<ApprovalApplication> refresh(String driverId) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return getApplication(driverId);
  }

  @override
  ResultFuture<ApprovalApplication> demoSetStatus({
    required String driverId,
    required ApprovalStatus status,
    List<String> rejectionReasons = const [],
  }) async {
    if (!AppConfig.isDemoAuthEnabled) {
      return const Error(
        AuthFailure('Demo approval controls are disabled in production.'),
      );
    }
    try {
      final current = await _local.read(driverId);
      final updated = ApprovalApplication(
        driverId: driverId,
        status: status,
        referenceNumber: current?.referenceNumber ??
            'RXC-DEMO-${DateTime.now().millisecondsSinceEpoch % 100000}',
        submittedAt: current?.submittedAt ?? DateTime.now().toUtc(),
        rejectionReasons: rejectionReasons,
        requiredCorrections: status.needsCorrection
            ? const [
                'Re-upload a clearer driving licence front image',
                'Ensure vehicle insurance is not expired',
              ]
            : const [],
        timeline: buildTimeline(status),
        documents: status == ApprovalStatus.approved
            ? defaultDocuments()
                .map(
                  (d) => DocumentReviewItem(
                    label: d.label,
                    statusLabel: 'Verified',
                    accepted: true,
                  ),
                )
                .toList()
            : status.needsCorrection
                ? const [
                    DocumentReviewItem(
                      label: 'Driving licence',
                      statusLabel: 'Rejected',
                      rejectionReason: 'Image unclear',
                    ),
                    DocumentReviewItem(
                      label: 'Vehicle insurance',
                      statusLabel: 'Rejected',
                      rejectionReason: 'Document expired',
                    ),
                    DocumentReviewItem(
                      label: 'Identity (Aadhaar)',
                      statusLabel: 'In review',
                    ),
                  ]
                : defaultDocuments(),
      );
      await _local.write(updated);
      return Success(updated);
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<ApprovalApplication> markResubmissionStarted(
    String driverId,
  ) async {
    try {
      final current = await _local.read(driverId);
      final updated = (current ??
              ApprovalApplication(
                driverId: driverId,
                status: ApprovalStatus.resubmissionRequired,
              ))
          .copyWith(
            status: ApprovalStatus.registrationIncomplete,
            timeline: buildTimeline(ApprovalStatus.registrationIncomplete),
          );
      await _local.write(updated);
      return Success(updated);
    } on CacheException catch (e) {
      return Error(CacheFailure(e.message));
    } catch (_) {
      return const Error(UnexpectedFailure());
    }
  }

  ApprovalApplication _enrich(ApprovalApplication app) {
    return app.copyWith(
      timeline: buildTimeline(app.status),
      documents: app.documents.isEmpty ? defaultDocuments() : app.documents,
    );
  }
}
