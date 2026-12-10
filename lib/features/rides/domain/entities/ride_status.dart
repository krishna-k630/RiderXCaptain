enum RideStatus {
  requested,
  accepting,
  accepted,
  declined,
  expired,
  cancelled,
  enRouteToPickup,
  arrivedAtPickup,
  inProgress,
  completed,
}

extension RideStatusX on RideStatus {
  String get label => switch (this) {
        RideStatus.requested => 'Requested',
        RideStatus.accepting => 'Accepting',
        RideStatus.accepted => 'Accepted',
        RideStatus.declined => 'Declined',
        RideStatus.expired => 'Expired',
        RideStatus.cancelled => 'Cancelled',
        RideStatus.enRouteToPickup => 'En route to pickup',
        RideStatus.arrivedAtPickup => 'Arrived at pickup',
        RideStatus.inProgress => 'In progress',
        RideStatus.completed => 'Completed',
      };

  bool get isTerminal =>
      this == RideStatus.declined ||
      this == RideStatus.expired ||
      this == RideStatus.cancelled ||
      this == RideStatus.completed;

  bool get isActiveAssignment =>
      this == RideStatus.accepted ||
      this == RideStatus.enRouteToPickup ||
      this == RideStatus.arrivedAtPickup ||
      this == RideStatus.inProgress;

  /// Phase 4 implements through [arrivedAtPickup]. Later states are prepared.
  bool get isPhase4Supported =>
      this != RideStatus.inProgress && this != RideStatus.completed;

  static RideStatus fromName(String? raw) {
    return RideStatus.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => RideStatus.requested,
    );
  }
}

/// Centralized ride state machine. Prevents invalid transitions.
class RideStateMachine {
  const RideStateMachine._();

  static const Map<RideStatus, Set<RideStatus>> _allowed = {
    RideStatus.requested: {
      RideStatus.accepting,
      RideStatus.declined,
      RideStatus.expired,
      RideStatus.cancelled,
    },
    RideStatus.accepting: {
      RideStatus.accepted,
      RideStatus.cancelled,
      RideStatus.expired,
      RideStatus.declined,
    },
    RideStatus.accepted: {
      RideStatus.enRouteToPickup,
      RideStatus.cancelled,
    },
    RideStatus.enRouteToPickup: {
      RideStatus.arrivedAtPickup,
      RideStatus.cancelled,
    },
    RideStatus.arrivedAtPickup: {
      RideStatus.inProgress, // Phase 5
      RideStatus.cancelled,
    },
    RideStatus.inProgress: {
      RideStatus.completed, // Phase 5
      RideStatus.cancelled,
    },
    RideStatus.declined: {},
    RideStatus.expired: {},
    RideStatus.cancelled: {},
    RideStatus.completed: {},
  };

  static bool canTransition(RideStatus from, RideStatus to) {
    return _allowed[from]?.contains(to) ?? false;
  }

  static RideStatus transition(RideStatus from, RideStatus to) {
    if (!canTransition(from, to)) {
      throw StateError('Invalid ride transition: ${from.name} → ${to.name}');
    }
    return to;
  }
}
