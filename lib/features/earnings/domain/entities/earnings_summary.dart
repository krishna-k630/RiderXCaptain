import 'package:equatable/equatable.dart';

class EarningsSummary extends Equatable {
  const EarningsSummary({
    required this.todayEarnings,
    required this.completedRides,
    required this.onlineDuration,
    required this.averagePerRide,
    required this.dailyTarget,
    required this.incentiveProgress,
    this.isDemoSample = false,
  });

  final double todayEarnings;
  final int completedRides;
  final Duration onlineDuration;
  final double averagePerRide;
  final double dailyTarget;
  final double incentiveProgress;
  final bool isDemoSample;

  factory EarningsSummary.zero() => const EarningsSummary(
        todayEarnings: 0,
        completedRides: 0,
        onlineDuration: Duration.zero,
        averagePerRide: 0,
        dailyTarget: 1000,
        incentiveProgress: 0,
      );

  @override
  List<Object?> get props => [
        todayEarnings,
        completedRides,
        onlineDuration,
        averagePerRide,
        dailyTarget,
        incentiveProgress,
        isDemoSample,
      ];
}
