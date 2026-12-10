import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../services/storage/local_storage_service.dart';

class OnboardingState extends Equatable {
  const OnboardingState({
    this.pageIndex = 0,
    this.completed = false,
    this.loaded = false,
  });

  final int pageIndex;
  final bool completed;
  final bool loaded;

  OnboardingState copyWith({
    int? pageIndex,
    bool? completed,
    bool? loaded,
  }) {
    return OnboardingState(
      pageIndex: pageIndex ?? this.pageIndex,
      completed: completed ?? this.completed,
      loaded: loaded ?? this.loaded,
    );
  }

  @override
  List<Object?> get props => [pageIndex, completed, loaded];
}

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._localStorage) : super(const OnboardingState());

  final LocalStorageService _localStorage;

  Future<void> load() async {
    final completed =
        await _localStorage.getBool(StorageKeys.onboardingCompleted) ?? false;
    emit(state.copyWith(completed: completed, loaded: true));
  }

  void setPage(int index) {
    emit(state.copyWith(pageIndex: index));
  }

  Future<void> complete() async {
    await _localStorage.setBool(StorageKeys.onboardingCompleted, true);
    emit(state.copyWith(completed: true));
  }
}
