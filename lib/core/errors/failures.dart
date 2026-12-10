import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error. Please try again.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Check your network and retry.',
  ]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Unable to read local data.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication failed.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Invalid input.']);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Something went wrong.']);
}

class RideConflictFailure extends Failure {
  const RideConflictFailure([
    super.message = 'This ride was assigned to another captain.',
  ]);
}

class RideExpiredFailure extends Failure {
  const RideExpiredFailure([
    super.message = 'This ride request has expired.',
  ]);
}

class RideUnavailableFailure extends Failure {
  const RideUnavailableFailure([
    super.message = 'This ride is no longer available.',
  ]);
}
