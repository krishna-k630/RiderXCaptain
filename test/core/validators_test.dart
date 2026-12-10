import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/core/utils/validators.dart';

void main() {
  group('Validators.mobileNumber', () {
    test('accepts valid Indian mobiles', () {
      expect(Validators.mobileNumber('9876543210'), isNull);
      expect(Validators.mobileNumber('6123456789'), isNull);
    });

    test('rejects invalid mobiles', () {
      expect(Validators.mobileNumber(''), isNotNull);
      expect(Validators.mobileNumber('12345'), isNotNull);
      expect(Validators.mobileNumber('5876543210'), isNotNull);
    });
  });

  group('Validators.otp', () {
    test('accepts 6 digit OTP', () {
      expect(Validators.otp('123456'), isNull);
    });

    test('rejects short OTP', () {
      expect(Validators.otp('123'), isNotNull);
    });
  });

  group('Phase 2 validators', () {
    test('validates IFSC and PAN', () {
      expect(Validators.ifsc('HDFC0001234'), isNull);
      expect(Validators.ifsc('BAD'), isNotNull);
      expect(Validators.pan('ABCDE1234F'), isNull);
      expect(Validators.pan('123'), isNotNull);
    });

    test('validates account confirmation', () {
      expect(
        Validators.confirmAccountNumber('50100234567890', '50100234567890'),
        isNull,
      );
      expect(
        Validators.confirmAccountNumber('50100234567890', '111'),
        isNotNull,
      );
    });

    test('flags expired documents', () {
      expect(
        Validators.notExpired(DateTime(2020, 1, 1), field: 'Insurance'),
        contains('expired'),
      );
    });
  });
}
