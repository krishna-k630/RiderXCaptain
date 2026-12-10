import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/earnings_summary.dart';
import '../../domain/repositories/earnings_repository.dart';

class EarningsSummaryState extends Equatable {
  const EarningsSummaryState({
    this.summary = const EarningsSummary(
      todayEarnings: 0,
      completedRides: 0,
      onlineDuration: Duration.zero,
      averagePerRide: 0,
      dailyTarget: 1000,
      incentiveProgress: 0,
    ),
    this.loading = false,
    this.message,
  });

  final EarningsSummary summary;
  final bool loading;
  final String? message;

  EarningsSummaryState copyWith({
    EarningsSummary? summary,
    bool? loading,
    String? message,
  }) {
    return EarningsSummaryState(
      summary: summary ?? this.summary,
      loading: loading ?? this.loading,
      message: message,
    );
  }

  @override
  List<Object?> get props => [summary, loading, message];
}

class EarningsSummaryCubit extends Cubit<EarningsSummaryState> {
  EarningsSummaryCubit(this._repository) : super(const EarningsSummaryState());

  final EarningsRepository _repository;

  Future<void> load({
    required String driverId,
    required Duration onlineDuration,
  }) async {
    emit(state.copyWith(loading: true));
    final result = await _repository.todaySummary(
      driverId: driverId,
      onlineDuration: onlineDuration,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(loading: false, message: failure.message),
      ),
      (summary) => emit(
        state.copyWith(loading: false, summary: summary, message: null),
      ),
    );
  }
}
