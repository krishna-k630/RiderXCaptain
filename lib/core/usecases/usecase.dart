import 'package:equatable/equatable.dart';

import '../errors/failures.dart';

typedef ResultFuture<T> = Future<Result<T>>;

/// Lightweight Result type to keep domain logic free of UI concerns.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Error<T>;

  R fold<R>(R Function(Failure failure) onFailure, R Function(T data) onSuccess);
}

class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;

  @override
  R fold<R>(
    R Function(Failure failure) onFailure,
    R Function(T data) onSuccess,
  ) =>
      onSuccess(data);
}

class Error<T> extends Result<T> {
  const Error(this.failure);

  final Failure failure;

  @override
  R fold<R>(
    R Function(Failure failure) onFailure,
    R Function(T data) onSuccess,
  ) =>
      onFailure(failure);
}

abstract class UseCase<T, Params> {
  ResultFuture<T> call(Params params);
}

abstract class NoParamsUseCase<T> {
  ResultFuture<T> call();
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
