import 'package:equatable/equatable.dart';

import '../../../earnings/domain/entities/earnings_summary.dart';
import '../../../registration/domain/entities/registration_enums.dart';

class DashboardSnapshot extends Equatable {
  const DashboardSnapshot({
    required this.driverId,
    required this.displayName,
    required this.rating,
    required this.acceptanceRate,
    required this.vehicleCategory,
    required this.earnings,
    this.profilePhotoKey,
  });

  final String driverId;
  final String displayName;
  final double rating;
  final double acceptanceRate;
  final VehicleCategory? vehicleCategory;
  final EarningsSummary earnings;
  final String? profilePhotoKey;

  @override
  List<Object?> get props => [
        driverId,
        displayName,
        rating,
        acceptanceRate,
        vehicleCategory,
        earnings,
        profilePhotoKey,
      ];
}
