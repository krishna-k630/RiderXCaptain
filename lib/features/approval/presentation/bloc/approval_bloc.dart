import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../auth/domain/entities/driver.dart';
import '../../domain/entities/approval_application.dart';
import '../../domain/repositories/approval_repository.dart';

part 'approval_event.dart';
part 'approval_state.dart';

class ApprovalBloc extends Bloc<ApprovalEvent, ApprovalState> {
  ApprovalBloc(this._repository) : super(const ApprovalState()) {
    on<ApprovalStarted>(_onStarted);
    on<ApprovalRefreshed>(_onRefreshed);
    on<ApprovalDemoStatusRequested>(_onDemoStatus);
    on<ApprovalResubmitRequested>(_onResubmit);
  }

  final ApprovalRepository _repository;

  Future<void> _onStarted(
    ApprovalStarted event,
    Emitter<ApprovalState> emit,
  ) async {
    emit(state.copyWith(status: ApprovalLoadStatus.loading, clearMessage: true));
    final result = await _repository.getApplication(event.driverId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ApprovalLoadStatus.failure,
          message: failure.message,
        ),
      ),
      (app) => emit(
        state.copyWith(
          status: ApprovalLoadStatus.ready,
          application: app,
          isDemo: AppConfig.isDemoAuthEnabled,
        ),
      ),
    );
  }

  Future<void> _onRefreshed(
    ApprovalRefreshed event,
    Emitter<ApprovalState> emit,
  ) async {
    final driverId = state.application?.driverId ?? event.driverId;
    if (driverId == null) return;
    emit(state.copyWith(status: ApprovalLoadStatus.refreshing));
    final result = await _repository.refresh(driverId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ApprovalLoadStatus.failure,
          message: failure.message,
        ),
      ),
      (app) => emit(
        state.copyWith(
          status: ApprovalLoadStatus.ready,
          application: app,
          message: 'Status refreshed',
        ),
      ),
    );
  }

  Future<void> _onDemoStatus(
    ApprovalDemoStatusRequested event,
    Emitter<ApprovalState> emit,
  ) async {
    final driverId = state.application?.driverId;
    if (driverId == null) return;
    emit(state.copyWith(status: ApprovalLoadStatus.refreshing, clearMessage: true));
    final result = await _repository.demoSetStatus(
      driverId: driverId,
      status: event.status,
      rejectionReasons: event.rejectionReasons,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ApprovalLoadStatus.failure,
          message: failure.message,
        ),
      ),
      (app) => emit(
        state.copyWith(
          status: ApprovalLoadStatus.ready,
          application: app,
          message: 'Demo status set to ${event.status.label}',
        ),
      ),
    );
  }

  Future<void> _onResubmit(
    ApprovalResubmitRequested event,
    Emitter<ApprovalState> emit,
  ) async {
    final driverId = state.application?.driverId;
    if (driverId == null) return;
    final result = await _repository.markResubmissionStarted(driverId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ApprovalLoadStatus.failure,
          message: failure.message,
        ),
      ),
      (app) => emit(
        state.copyWith(
          status: ApprovalLoadStatus.ready,
          application: app,
          navigateToRegistration: true,
          message: 'Update the requested documents and resubmit.',
        ),
      ),
    );
  }
}
