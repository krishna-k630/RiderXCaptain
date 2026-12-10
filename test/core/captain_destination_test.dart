import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/core/constants/app_constants.dart';
import 'package:ridex_captain/core/router/captain_destination.dart';
import 'package:ridex_captain/features/auth/domain/entities/driver.dart';

void main() {
  group('destinationForDriver', () {
    test('routes new captains to registration', () {
      const driver = Driver(
        id: '1',
        mobileNumber: '+919999999999',
        approvalStatus: ApprovalStatus.registrationIncomplete,
        isNewDriver: true,
      );
      expect(destinationForDriver(driver), RoutePaths.registration);
    });

    test('routes pending captains to approval', () {
      const driver = Driver(
        id: '1',
        mobileNumber: '+919999999999',
        approvalStatus: ApprovalStatus.underReview,
      );
      expect(destinationForDriver(driver), RoutePaths.approval);
    });

    test('routes approved captains to home', () {
      const driver = Driver(
        id: '1',
        mobileNumber: '+919876543210',
        approvalStatus: ApprovalStatus.approved,
      );
      expect(destinationForDriver(driver), RoutePaths.home);
    });

    test('routes suspended captains to restricted screen', () {
      const driver = Driver(
        id: '1',
        mobileNumber: '+919999999999',
        approvalStatus: ApprovalStatus.suspended,
      );
      expect(destinationForDriver(driver), RoutePaths.accountRestricted);
    });
  });
}
