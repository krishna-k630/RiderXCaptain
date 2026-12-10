import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/features/rides/domain/entities/ride_status.dart';

void main() {
  group('RideStateMachine', () {
    test('allows requested → accepting → accepted → enRoute → arrived', () {
      expect(
        RideStateMachine.canTransition(
          RideStatus.requested,
          RideStatus.accepting,
        ),
        isTrue,
      );
      expect(
        RideStateMachine.canTransition(
          RideStatus.accepting,
          RideStatus.accepted,
        ),
        isTrue,
      );
      expect(
        RideStateMachine.canTransition(
          RideStatus.accepted,
          RideStatus.enRouteToPickup,
        ),
        isTrue,
      );
      expect(
        RideStateMachine.canTransition(
          RideStatus.enRouteToPickup,
          RideStatus.arrivedAtPickup,
        ),
        isTrue,
      );
    });

    test('blocks invalid jumps', () {
      expect(
        RideStateMachine.canTransition(
          RideStatus.requested,
          RideStatus.inProgress,
        ),
        isFalse,
      );
      expect(
        RideStateMachine.canTransition(
          RideStatus.declined,
          RideStatus.accepted,
        ),
        isFalse,
      );
      expect(
        () => RideStateMachine.transition(
          RideStatus.expired,
          RideStatus.accepted,
        ),
        throwsStateError,
      );
    });

    test('prepares Phase 5 transitions without enabling them in Phase 4 UI', () {
      expect(
        RideStateMachine.canTransition(
          RideStatus.arrivedAtPickup,
          RideStatus.inProgress,
        ),
        isTrue,
      );
      expect(
        RideStateMachine.canTransition(
          RideStatus.inProgress,
          RideStatus.completed,
        ),
        isTrue,
      );
      expect(RideStatus.inProgress.isPhase4Supported, isFalse);
    });
  });
}
