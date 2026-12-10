import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/entities/driver.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc(this._repository) : super(const DashboardState()) {
    on<DashboardStarted>(_onStarted);
    on<DashboardRefreshed>(_onRefreshed);
  }

  final DashboardRepository _repository;

  Future<void> _onStarted(
    DashboardStarted event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(status: DashboardStatus.loading, driver: event.driver));
    final result = await _repository.load(
      driver: event.driver,
      onlineDuration: event.onlineDuration,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: DashboardStatus.failure,
          message: failure.message,
        ),
      ),
      (snapshot) => emit(
        state.copyWith(
          status: DashboardStatus.ready,
          snapshot: snapshot,
          clearMessage: true,
        ),
      ),
    );
  }

  Future<void> _onRefreshed(
    DashboardRefreshed event,
    Emitter<DashboardState> emit,
  ) async {
    final driver = state.driver;
    if (driver == null) return;
    add(
      DashboardStarted(
        driver: driver,
        onlineDuration: event.onlineDuration,
      ),
    );
  }
}
