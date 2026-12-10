import 'package:geocoding/geocoding.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../services/location/location_tracking_service.dart';
import '../../domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl(
    this._tracking, {
    Geocoding? geocoding,
  }) : _geocoding = geocoding ?? Geocoding();

  final LocationTrackingService _tracking;
  final Geocoding _geocoding;

  @override
  CaptainLocationSample? get lastKnown => _tracking.lastKnown;

  @override
  Future<bool> isGpsEnabled() => _tracking.isGpsEnabled();

  @override
  Future<LocationPermissionPhase> permissionStatus() =>
      _tracking.permissionStatus();

  @override
  Future<LocationPermissionPhase> requestPermission() =>
      _tracking.requestPermission();

  @override
  Future<bool> openLocationSettings() => _tracking.openLocationSettings();

  @override
  Future<bool> openAppSettings() => _tracking.openAppSettings();

  @override
  ResultFuture<CaptainLocationSample> currentLocation() async {
    try {
      final sample = await _tracking.getCurrentLocation();
      if (sample == null) {
        return const Error(
          ValidationFailure(
            'Unable to read GPS location. Check permissions and GPS.',
          ),
        );
      }
      return Success(sample);
    } catch (e) {
      return Error(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Stream<CaptainLocationSample> watch({required LocationTrackingMode mode}) =>
      _tracking.watchLocation(mode: mode);

  @override
  Future<void> stopTracking() => _tracking.stop();

  @override
  ResultFuture<ResolvedAddress> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final places = await _geocoding.placemarkFromCoordinates(
        latitude,
        longitude,
      );
      if (places.isEmpty) {
        return const Error(
          ServerFailure('No address found for current coordinates.'),
        );
      }
      final place = places.first;
      final parts = <String>[
        if ((place.name ?? '').trim().isNotEmpty &&
            !_looksLikePlusCode(place.name!))
          place.name!.trim(),
        if ((place.subLocality ?? '').trim().isNotEmpty)
          place.subLocality!.trim(),
        if ((place.locality ?? '').trim().isNotEmpty) place.locality!.trim(),
        if ((place.administrativeArea ?? '').trim().isNotEmpty)
          place.administrativeArea!.trim(),
        if ((place.postalCode ?? '').trim().isNotEmpty)
          place.postalCode!.trim(),
      ];

      final readable = parts.where((p) => !_looksLikePlusCode(p)).toList();
      if (readable.isNotEmpty) {
        return Success(
          ResolvedAddress(
            formatted: readable.join(', '),
            plusCode: _looksLikePlusCode(place.name ?? '') ? place.name : null,
          ),
        );
      }

      final fallback = parts.isNotEmpty
          ? parts.join(', ')
          : 'Lat ${latitude.toStringAsFixed(5)}, Lng ${longitude.toStringAsFixed(5)}';
      return Success(
        ResolvedAddress(
          formatted: fallback,
          isPlusCodeOnly: _looksLikePlusCode(fallback),
        ),
      );
    } catch (_) {
      return const Error(
        ServerFailure(
          'Address lookup failed. Showing coordinates until network recovers.',
        ),
      );
    }
  }

  bool _looksLikePlusCode(String value) {
    final v = value.trim();
    return RegExp(r'^[A-Z0-9]{4,}\+[A-Z0-9]{2,}').hasMatch(v) ||
        (v.contains('+') && !v.contains(' '));
  }
}
