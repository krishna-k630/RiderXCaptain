import 'package:equatable/equatable.dart';

class BankDetails extends Equatable {
  const BankDetails({
    this.accountHolderName = '',
    this.bankName = '',
    this.accountNumber = '',
    this.confirmAccountNumber = '',
    this.ifscCode = '',
    this.upiId = '',
    this.verificationStatus = BankVerificationStatus.notStarted,
  });

  final String accountHolderName;
  final String bankName;
  final String accountNumber;
  final String confirmAccountNumber;
  final String ifscCode;
  final String upiId;
  final BankVerificationStatus verificationStatus;

  String get maskedAccountNumber {
    final digits = accountNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return '••••';
    return 'XXXXXX${digits.substring(digits.length - 4)}';
  }

  bool get numbersMatch =>
      accountNumber.isNotEmpty && accountNumber == confirmAccountNumber;

  bool get isComplete =>
      accountHolderName.trim().isNotEmpty &&
      bankName.trim().isNotEmpty &&
      accountNumber.trim().length >= 9 &&
      numbersMatch &&
      RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(ifscCode.trim().toUpperCase());

  /// Public JSON omits full account numbers — only masked + IFSC meta.
  Map<String, dynamic> toPublicJson() => {
        'accountHolderName': accountHolderName,
        'bankName': bankName,
        'maskedAccountNumber': maskedAccountNumber,
        'ifscCode': ifscCode.toUpperCase(),
        'upiId': upiId,
        'verificationStatus': verificationStatus.name,
        'accountLast4': accountNumber.length >= 4
            ? accountNumber.substring(accountNumber.length - 4)
            : '',
      };

  /// Secure payload for encrypted storage only (demo drafts).
  Map<String, dynamic> toSecureJson() => {
        ...toPublicJson(),
        'accountNumber': accountNumber,
        'confirmAccountNumber': confirmAccountNumber,
      };

  factory BankDetails.fromSecureJson(Map<String, dynamic> json) {
    return BankDetails(
      accountHolderName: json['accountHolderName'] as String? ?? '',
      bankName: json['bankName'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      confirmAccountNumber: json['confirmAccountNumber'] as String? ?? '',
      ifscCode: json['ifscCode'] as String? ?? '',
      upiId: json['upiId'] as String? ?? '',
      verificationStatus: BankVerificationStatus.values.firstWhere(
        (e) => e.name == json['verificationStatus'],
        orElse: () => BankVerificationStatus.notStarted,
      ),
    );
  }

  factory BankDetails.fromPublicJson(Map<String, dynamic> json) {
    return BankDetails(
      accountHolderName: json['accountHolderName'] as String? ?? '',
      bankName: json['bankName'] as String? ?? '',
      accountNumber: '',
      confirmAccountNumber: '',
      ifscCode: json['ifscCode'] as String? ?? '',
      upiId: json['upiId'] as String? ?? '',
      verificationStatus: BankVerificationStatus.values.firstWhere(
        (e) => e.name == json['verificationStatus'],
        orElse: () => BankVerificationStatus.notStarted,
      ),
    );
  }

  BankDetails copyWith({
    String? accountHolderName,
    String? bankName,
    String? accountNumber,
    String? confirmAccountNumber,
    String? ifscCode,
    String? upiId,
    BankVerificationStatus? verificationStatus,
  }) {
    return BankDetails(
      accountHolderName: accountHolderName ?? this.accountHolderName,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      confirmAccountNumber: confirmAccountNumber ?? this.confirmAccountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      upiId: upiId ?? this.upiId,
      verificationStatus: verificationStatus ?? this.verificationStatus,
    );
  }

  @override
  List<Object?> get props => [
        accountHolderName,
        bankName,
        accountNumber,
        confirmAccountNumber,
        ifscCode,
        upiId,
        verificationStatus,
      ];
}

enum BankVerificationStatus {
  notStarted,
  pending,
  verified,
  failed,
}
