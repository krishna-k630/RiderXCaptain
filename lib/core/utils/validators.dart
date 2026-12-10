import '../config/app_config.dart';

class Validators {
  const Validators._();

  static String? mobileNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your mobile number';
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(trimmed)) {
      return 'Enter a valid 10-digit Indian mobile number';
    }
    return null;
  }

  static String? otp(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter the OTP';
    }
    if (trimmed.length != AppConfig.otpLength) {
      return 'OTP must be ${AppConfig.otpLength} digits';
    }
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return 'OTP must contain only digits';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter email address';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? requiredField(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required';
    }
    return null;
  }

  static String? pincode(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter pincode';
    if (!RegExp(r'^\d{6}$').hasMatch(trimmed)) {
      return 'Enter a valid 6-digit pincode';
    }
    return null;
  }

  static String? pan(String? value) {
    final trimmed = (value ?? '').trim().toUpperCase();
    if (trimmed.isEmpty) return 'Enter PAN number';
    if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(trimmed)) {
      return 'Enter a valid PAN (e.g. ABCDE1234F)';
    }
    return null;
  }

  static String? aadhaarLast4(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter last 4 digits of Aadhaar';
    if (!RegExp(r'^\d{4}$').hasMatch(trimmed)) {
      return 'Enter exactly 4 digits (demo — no full Aadhaar)';
    }
    return null;
  }

  static String? ifsc(String? value) {
    final trimmed = (value ?? '').trim().toUpperCase();
    if (trimmed.isEmpty) return 'Enter IFSC code';
    if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(trimmed)) {
      return 'Enter a valid IFSC (e.g. HDFC0001234)';
    }
    return null;
  }

  static String? accountNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter account number';
    if (!RegExp(r'^\d{9,18}$').hasMatch(trimmed)) {
      return 'Account number must be 9–18 digits';
    }
    return null;
  }

  static String? confirmAccountNumber(String? value, String original) {
    final error = accountNumber(value);
    if (error != null) return error;
    if (value?.trim() != original.trim()) {
      return 'Account numbers do not match';
    }
    return null;
  }

  static String? licenceNumber(String? value) {
    final trimmed = (value ?? '').trim().toUpperCase();
    if (trimmed.isEmpty) return 'Enter driving licence number';
    if (trimmed.length < 8) return 'Licence number looks too short';
    return null;
  }

  static String? vehicleRegistration(String? value) {
    final trimmed = (value ?? '').trim().toUpperCase();
    if (trimmed.isEmpty) return 'Enter vehicle registration number';
    if (trimmed.length < 6) return 'Enter a valid registration number';
    return null;
  }

  static String? dateRequired(DateTime? value, {String field = 'Date'}) {
    if (value == null) return '$field is required';
    return null;
  }

  static String? notExpired(DateTime? value, {String field = 'Document'}) {
    if (value == null) return '$field expiry is required';
    if (value.isBefore(DateTime.now())) {
      return '$field is expired. Upload a valid document.';
    }
    return null;
  }
}
