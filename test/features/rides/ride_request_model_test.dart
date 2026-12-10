import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/features/rides/domain/entities/ride_enums.dart';
import 'package:ridex_captain/features/rides/domain/entities/ride_request.dart';
import 'package:ridex_captain/features/rides/domain/entities/ride_status.dart';
import 'package:ridex_captain/features/registration/domain/entities/registration_enums.dart';

void main() {
  group('RideRequest', () {
    final created = DateTime.utc(2026, 3, 8, 10);
    final expires = DateTime.utc(2026, 3, 8, 10, 0, 20);

    RideRequest build() => RideRequest(
          id: 'ride_1',
          customer: const RideCustomerPreview(
            id: 'c1',
            name: 'Aarav',
            rating: 4.8,
          ),
          pickupAddress: 'MG Road',
          pickup: const GeoPoint(latitude: 12.97, longitude: 77.59),
          destinationAddress: 'Airport',
          destination: const GeoPoint(latitude: 13.20, longitude: 77.70),
          vehicleCategory: RideVehicleCategory.bike,
          distanceToPickupMeters: 800,
          estimatedTripDistanceMeters: 22000,
          estimatedTripDuration: const Duration(minutes: 35),
          estimatedCaptainEarningsInr: 180,
          estimatedTotalFareInr: 240,
          paymentMethod: RidePaymentMethod.upi,
          createdAt: created,
          expiresAt: expires,
          status: RideStatus.requested,
        );

    test('round-trips JSON', () {
      final original = build();
      final decoded = RideRequest.fromJson(original.toJson());
      expect(decoded, original);
    });

    test('validates expiry after createdAt', () {
      expect(
        () => RideRequest.fromJson({
          ...build().toJson(),
          'expiresAt': created.toIso8601String(),
        }),
        throwsFormatException,
      );
    });

    test('remainingFraction uses absolute expiry', () {
      final request = build();
      final mid = DateTime.utc(2026, 3, 8, 10, 0, 10);
      expect(
        request.remainingFraction(
          totalTimeout: const Duration(seconds: 20),
          now: mid,
        ),
        closeTo(0.5, 0.01),
      );
    });

    test('vehicle category matching', () {
      expect(
        RideVehicleCategory.bike.matchesCaptain(VehicleCategory.bike),
        isTrue,
      );
      expect(
        RideVehicleCategory.cab.matchesCaptain(VehicleCategory.sedan),
        isTrue,
      );
      expect(
        RideVehicleCategory.auto.matchesCaptain(VehicleCategory.bike),
        isFalse,
      );
    });
  });
}
