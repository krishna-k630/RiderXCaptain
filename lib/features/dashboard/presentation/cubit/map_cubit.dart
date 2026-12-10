import 'dart:async';
import 'dart:ui' as ui;

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../services/location/location_tracking_service.dart';
import '../../../registration/domain/entities/registration_enums.dart';
import '../../../rides/domain/entities/ride_enums.dart';
import '../../../rides/domain/entities/route_info.dart';

class MapState extends Equatable {
  const MapState({
    this.controllerReady = false,
    this.followCaptain = true,
    this.markers = const {},
    this.polylines = const {},
    this.mapStyleJson,
    this.errorMessage,
    this.hasCenteredOnce = false,
    this.rideOverlayActive = false,
  });

  final bool controllerReady;
  final bool followCaptain;
  final Set<Marker> markers;
  final Set<Polyline> polylines;
  final String? mapStyleJson;
  final String? errorMessage;
  final bool hasCenteredOnce;
  final bool rideOverlayActive;

  MapState copyWith({
    bool? controllerReady,
    bool? followCaptain,
    Set<Marker>? markers,
    Set<Polyline>? polylines,
    String? mapStyleJson,
    String? errorMessage,
    bool? hasCenteredOnce,
    bool? rideOverlayActive,
    bool clearError = false,
  }) {
    return MapState(
      controllerReady: controllerReady ?? this.controllerReady,
      followCaptain: followCaptain ?? this.followCaptain,
      markers: markers ?? this.markers,
      polylines: polylines ?? this.polylines,
      mapStyleJson: mapStyleJson ?? this.mapStyleJson,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      hasCenteredOnce: hasCenteredOnce ?? this.hasCenteredOnce,
      rideOverlayActive: rideOverlayActive ?? this.rideOverlayActive,
    );
  }

  @override
  List<Object?> get props => [
        controllerReady,
        followCaptain,
        markers,
        polylines,
        mapStyleJson,
        errorMessage,
        hasCenteredOnce,
        rideOverlayActive,
      ];
}

class MapCubit extends Cubit<MapState> {
  MapCubit() : super(const MapState());

  GoogleMapController? _controller;
  BitmapDescriptor? _bikeIcon;
  BitmapDescriptor? _autoIcon;
  BitmapDescriptor? _cabIcon;
  LatLng? _lastTarget;
  double _lastHeading = 0;
  Marker? _captainMarker;
  final Map<MarkerId, Marker> _rideMarkers = {};
  final Map<PolylineId, Polyline> _ridePolylines = {};

  Future<void> onMapCreated(GoogleMapController controller) async {
    _controller = controller;
    emit(state.copyWith(controllerReady: true, clearError: true));
    await _ensureIcons();
  }

  Future<void> applyTheme({required bool isDark}) async {
    try {
      final asset = isDark
          ? 'assets/map_styles/map_style_dark.json'
          : 'assets/map_styles/map_style_light.json';
      final style = await rootBundle.loadString(asset);
      emit(state.copyWith(mapStyleJson: style));
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Unable to apply map style'));
    }
  }

  void onCameraMoveStartedByUser() {
    emit(state.copyWith(followCaptain: false));
  }

  void enableFollow() {
    emit(state.copyWith(followCaptain: true));
    final target = _lastTarget;
    if (target != null) {
      unawaited(
        _controller?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: target,
              zoom: 16.2,
              bearing: _lastHeading,
              tilt: 0,
            ),
          ),
        ),
      );
    }
  }

  Future<void> updateCaptainLocation({
    required CaptainLocationSample sample,
    VehicleCategory? category,
  }) async {
    await _ensureIcons();
    final target = LatLng(sample.latitude, sample.longitude);
    _lastTarget = target;
    _lastHeading = sample.heading.isNaN ? _lastHeading : sample.heading;

    final icon = _iconFor(category);
    _captainMarker = Marker(
      markerId: const MarkerId('captain_vehicle'),
      position: target,
      rotation: _lastHeading,
      flat: true,
      anchor: const Offset(0.5, 0.5),
      icon: icon,
      infoWindow: InfoWindow(
        title: 'You',
        snippet: category?.label ?? 'Captain',
      ),
      zIndexInt: 10,
    );

    _emitMarkers();

    if (!state.controllerReady || _controller == null) return;
    if (state.rideOverlayActive) return;

    if (!state.hasCenteredOnce || state.followCaptain) {
      await _controller!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: target,
            zoom: state.hasCenteredOnce ? 16.2 : 15.5,
            bearing: state.followCaptain ? _lastHeading : 0,
          ),
        ),
      );
      if (!state.hasCenteredOnce) {
        emit(state.copyWith(hasCenteredOnce: true));
      }
    }
  }

  Future<void> showIncomingRequestOverlay({
    required GeoPoint pickup,
    required GeoPoint destination,
    List<GeoPoint> stops = const [],
    RouteInfo? pickupRoute,
    RouteInfo? tripRoute,
  }) async {
    _rideMarkers
      ..clear()
      ..[const MarkerId('pickup')] = Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(pickup.latitude, pickup.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: 'Pickup'),
        zIndexInt: 5,
      )
      ..[const MarkerId('destination')] = Marker(
        markerId: const MarkerId('destination'),
        position: LatLng(destination.latitude, destination.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: const InfoWindow(title: 'Destination'),
        zIndexInt: 5,
      );

    for (var i = 0; i < stops.length; i++) {
      final stop = stops[i];
      final id = MarkerId('stop_$i');
      _rideMarkers[id] = Marker(
        markerId: id,
        position: LatLng(stop.latitude, stop.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
        infoWindow: InfoWindow(title: 'Stop ${i + 1}'),
      );
    }

    _ridePolylines.clear();
    final preview = pickupRoute ?? tripRoute;
    if (preview != null && preview.points.isNotEmpty) {
      _ridePolylines[const PolylineId('request_route')] = Polyline(
        polylineId: const PolylineId('request_route'),
        points: preview.points
            .map((p) => LatLng(p.latitude, p.longitude))
            .toList(),
        color: AppColors.primaryDark,
        width: 5,
      );
    }

    emit(state.copyWith(followCaptain: false, rideOverlayActive: true));
    _emitMarkers();
    await _fitBounds([
      LatLng(pickup.latitude, pickup.longitude),
      LatLng(destination.latitude, destination.longitude),
      if (_lastTarget != null) _lastTarget!,
      ...?preview?.points.map((p) => LatLng(p.latitude, p.longitude)),
    ]);
  }

  Future<void> showPickupNavigationOverlay({
    required GeoPoint pickup,
    RouteInfo? route,
  }) async {
    _rideMarkers
      ..clear()
      ..[const MarkerId('pickup')] = Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(pickup.latitude, pickup.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: 'Pickup'),
        zIndexInt: 5,
      );

    _ridePolylines.clear();
    if (route != null && route.points.isNotEmpty) {
      _ridePolylines[const PolylineId('pickup_route')] = Polyline(
        polylineId: const PolylineId('pickup_route'),
        points:
            route.points.map((p) => LatLng(p.latitude, p.longitude)).toList(),
        color: AppColors.primary,
        width: 6,
      );
    }

    emit(state.copyWith(followCaptain: false, rideOverlayActive: true));
    _emitMarkers();
    await _fitBounds([
      LatLng(pickup.latitude, pickup.longitude),
      if (_lastTarget != null) _lastTarget!,
      ...?route?.points.map((p) => LatLng(p.latitude, p.longitude)),
    ]);
  }

  Future<void> clearRideOverlays() async {
    _rideMarkers.clear();
    _ridePolylines.clear();
    emit(state.copyWith(rideOverlayActive: false, followCaptain: true));
    _emitMarkers();
    if (_lastTarget != null) {
      unawaited(
        _controller?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: _lastTarget!, zoom: 16.2),
          ),
        ),
      );
    }
  }

  void reportError(String message) {
    emit(state.copyWith(errorMessage: message));
  }

  void _emitMarkers() {
    final markers = <Marker>{
      if (_captainMarker != null) _captainMarker!,
      ..._rideMarkers.values,
    };
    emit(
      state.copyWith(
        markers: markers,
        polylines: {..._ridePolylines.values},
      ),
    );
  }

  Future<void> _fitBounds(List<LatLng> points) async {
    if (_controller == null || points.isEmpty) return;
    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;
    for (final p in points) {
      minLat = minLat < p.latitude ? minLat : p.latitude;
      maxLat = maxLat > p.latitude ? maxLat : p.latitude;
      minLng = minLng < p.longitude ? minLng : p.longitude;
      maxLng = maxLng > p.longitude ? maxLng : p.longitude;
    }
    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
    try {
      await _controller!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 72));
    } catch (_) {
      await _controller!.animateCamera(
        CameraUpdate.newLatLngZoom(points.first, 14),
      );
    }
  }

  BitmapDescriptor _iconFor(VehicleCategory? category) {
    return switch (category) {
      VehicleCategory.bike => _bikeIcon ?? BitmapDescriptor.defaultMarker,
      VehicleCategory.auto => _autoIcon ?? BitmapDescriptor.defaultMarker,
      VehicleCategory.miniCab ||
      VehicleCategory.sedan ||
      VehicleCategory.suv =>
        _cabIcon ?? BitmapDescriptor.defaultMarker,
      null => _bikeIcon ?? BitmapDescriptor.defaultMarker,
    };
  }

  Future<void> _ensureIcons() async {
    _bikeIcon ??= await _drawMarker(Icons.two_wheeler, const Color(0xFF0FA3A3));
    _autoIcon ??=
        await _drawMarker(Icons.electric_rickshaw, const Color(0xFFFFB020));
    _cabIcon ??=
        await _drawMarker(Icons.directions_car_filled, const Color(0xFF087F8C));
  }

  Future<BitmapDescriptor> _drawMarker(IconData icon, Color color) async {
    const size = 96.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..color = color;
    canvas.drawCircle(const Offset(size / 2, size / 2), size / 2, paint);
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontSize: 48,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        color: Colors.white,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((size - textPainter.width) / 2, (size - textPainter.height) / 2),
    );
    final image =
        await recorder.endRecording().toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.bytes(bytes!.buffer.asUint8List());
  }

  @override
  Future<void> close() {
    _controller = null;
    return super.close();
  }
}
