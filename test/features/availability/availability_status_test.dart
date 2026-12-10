import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/features/auth/domain/entities/driver.dart';
import 'package:ridex_captain/features/availability/domain/repositories/availability_repository.dart';

void main() {
  test('only approved captains can go online', () {
    expect(ApprovalStatus.approved.canGoOnline, isTrue);
    expect(ApprovalStatus.underReview.canGoOnline, isFalse);
    expect(ApprovalStatus.rejected.canGoOnline, isFalse);
    expect(ApprovalStatus.suspended.canGoOnline, isFalse);
    expect(ApprovalStatus.registrationIncomplete.canGoOnline, isFalse);
  });

  test('availability status names cover Phase 3 contract', () {
    expect(
      CaptainAvailabilityStatus.values.map((e) => e.name),
      containsAll([
        'offline',
        'checkingPermissions',
        'connecting',
        'online',
        'busy',
        'onRide',
        'reconnecting',
        'error',
      ]),
    );
  });
}
