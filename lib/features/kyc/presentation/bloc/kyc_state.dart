part of 'kyc_bloc.dart';

class KycState extends Equatable {
  const KycState({
    required this.identity,
    this.busyType,
    this.message,
  });

  final IdentityDocuments identity;
  final DocumentType? busyType;
  final String? message;

  KycState copyWith({
    IdentityDocuments? identity,
    DocumentType? busyType,
    String? message,
    bool clearBusy = false,
    bool clearMessage = false,
  }) {
    return KycState(
      identity: identity ?? this.identity,
      busyType: clearBusy ? null : busyType ?? this.busyType,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [identity, busyType, message];
}
