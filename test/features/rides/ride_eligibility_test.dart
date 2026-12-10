import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/features/rides/presentation/bloc/ride_request_bloc.dart';

void main() {
  test('eligibility requires online approved captain with GPS and no active ride', () {
    const blocked = RideEligibility.blocked();
    expect(blocked.canReceiveRequests, isFalse);

    const eligible = RideEligibility(
      isAuthenticated: true,
      isApproved: true,
      isOnline: true,
      hasGpsFix: true,
      hasLocationPermission: true,
      hasActiveRide: false,
    );
    expect(eligible.canReceiveRequests, isTrue);

    expect(
      eligible.copyWith(isOnline: false).canReceiveRequests,
      isFalse,
    );
    expect(
      eligible.copyWith(hasActiveRide: true).canReceiveRequests,
      isFalse,
    );
  });
}
