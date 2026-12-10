import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../services/location/location_tracking_service.dart';
import '../../../../shared/widgets/rx_button.dart';
import '../../../../shared/widgets/rx_loading.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../availability/domain/repositories/availability_repository.dart';
import '../../../dashboard/presentation/cubit/map_cubit.dart';
import '../../../location/presentation/bloc/location_tracking_bloc.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/entities/active_ride.dart';
import '../../domain/entities/ride_status.dart';
import '../bloc/active_ride_bloc.dart';

class PickupNavigationPage extends StatelessWidget {
  const PickupNavigationPage({super.key, required this.ride});

  final ActiveRide ride;

  @override
  Widget build(BuildContext context) {
    final session = context.read<AuthBloc>().state.session;
    final driverId = session?.driver.id ?? '';
    final accessToken = session?.accessToken;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ActiveRideBloc(
            rideRequestRepository: sl(),
            routeRepository: sl(),
            locationTrackingService: sl(),
            deliveryLocationTracker: sl(),
            driverId: driverId,
            accessToken: accessToken,
          )..add(ActiveRideAssigned(ride)),
        ),
        BlocProvider(create: (_) => sl<MapCubit>()),
        BlocProvider(
          create: (_) {
            final bloc = sl<LocationTrackingBloc>();
            if (driverId.isNotEmpty) {
              bloc.add(
                LocationTrackingStarted(
                  driverId: driverId,
                  mode: LocationTrackingMode.activeRide,
                ),
              );
            }
            return bloc;
          },
        ),
      ],
      child: _PickupNavigationView(ride: ride, driverId: driverId),
    );
  }
}

class _PickupNavigationView extends StatefulWidget {
  const _PickupNavigationView({
    required this.ride,
    required this.driverId,
  });

  final ActiveRide ride;
  final String driverId;

  @override
  State<_PickupNavigationView> createState() => _PickupNavigationViewState();
}

class _PickupNavigationViewState extends State<_PickupNavigationView> {
  static const _fallback = CameraPosition(
    target: LatLng(20.5937, 78.9629),
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      context.read<MapCubit>().applyTheme(isDark: isDark);
    });
  }

  Future<void> _openExternalMaps(ActiveRide ride) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${ride.pickup.latitude},${ride.pickup.longitude}'
      '&travelmode=driving',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _call(ActiveRide ride) async {
    final uri = Uri(scheme: 'tel', path: ride.customerPhone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _message(ActiveRide ride) async {
    final uri = Uri(
      scheme: 'sms',
      path: ride.customerPhone,
      queryParameters: {
        'body':
            'Hi ${ride.customer.name}, I am your RideX captain on the way.',
      },
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel ride?'),
        content: const Text(
          'Cancelling after acceptance may affect your acceptance score.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep ride'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel ride'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<ActiveRideBloc>().add(const ActiveRideCancelPressed());
    }
  }

  Future<void> _restoreOnlineAndGoHome() async {
    final driverId = widget.driverId;
    if (driverId.isNotEmpty) {
      await sl<AvailabilityRepository>().setStatus(
        driverId: driverId,
        status: CaptainAvailabilityStatus.online,
      );
    }
    if (mounted) context.go(RoutePaths.home);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ActiveRideBloc, ActiveRideState>(
          listenWhen: (p, c) => p.route != c.route || p.ride != c.ride,
          listener: (context, state) {
            final ride = state.ride;
            if (ride == null) return;
            context.read<MapCubit>().showPickupNavigationOverlay(
                  pickup: ride.pickup,
                  route: state.route,
                );
          },
        ),
        BlocListener<LocationTrackingBloc, LocationTrackingState>(
          listenWhen: (p, c) => p.sample != c.sample,
          listener: (context, loc) {
            final sample = loc.sample;
            if (sample == null) return;
            context.read<MapCubit>().updateCaptainLocation(sample: sample);
            context
                .read<ActiveRideBloc>()
                .add(const ActiveRideRouteRefreshRequested());
          },
        ),
        BlocListener<ActiveRideBloc, ActiveRideState>(
          listenWhen: (p, c) =>
              p.arrivedConfirmed != c.arrivedConfirmed ||
              p.cancelCompleted != c.cancelCompleted,
          listener: (context, state) async {
            if (state.cancelCompleted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ride cancelled')),
              );
              await _restoreOnlineAndGoHome();
              return;
            }
            if (state.arrivedConfirmed) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Arrived at pickup. Trip start continues in Phase 5.',
                  ),
                ),
              );
            }
          },
        ),
        BlocListener<SettingsCubit, SettingsState>(
          listener: (context, settings) {
            final platformDark =
                MediaQuery.platformBrightnessOf(context) == Brightness.dark;
            final isDark = settings.themeMode == ThemeMode.dark ||
                (settings.themeMode == ThemeMode.system && platformDark);
            context.read<MapCubit>().applyTheme(isDark: isDark);
          },
        ),
      ],
      child: Scaffold(
        body: BlocBuilder<ActiveRideBloc, ActiveRideState>(
          builder: (context, state) {
            final ride = state.ride ?? widget.ride;
            return Stack(
              children: [
                BlocBuilder<MapCubit, MapState>(
                  builder: (context, mapState) {
                    return GoogleMap(
                      initialCameraPosition: _fallback,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      compassEnabled: true,
                      mapToolbarEnabled: false,
                      style: mapState.mapStyleJson,
                      markers: mapState.markers,
                      polylines: mapState.polylines,
                      onMapCreated: context.read<MapCubit>().onMapCreated,
                    );
                  },
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: () => context.go(RoutePaths.home),
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surface
                                  .withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              ride.status == RideStatus.arrivedAtPickup
                                  ? 'Arrived at pickup'
                                  : 'En route to pickup',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _PickupSheet(
                    ride: ride,
                    state: state,
                    onNavigate: () => _openExternalMaps(ride),
                    onCall: () => _call(ride),
                    onMessage: () => _message(ride),
                    onArrived: () => context
                        .read<ActiveRideBloc>()
                        .add(const ActiveRideArrivedPressed()),
                    onCancel: () => _confirmCancel(context),
                  ),
                ),
                if (state.isUpdating)
                  const ColoredBox(
                    color: Color(0x33000000),
                    child: RxLoading(message: 'Updating ride…'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PickupSheet extends StatelessWidget {
  const _PickupSheet({
    required this.ride,
    required this.state,
    required this.onNavigate,
    required this.onCall,
    required this.onMessage,
    required this.onArrived,
    required this.onCancel,
  });

  final ActiveRide ride;
  final ActiveRideState state;
  final VoidCallback onNavigate;
  final VoidCallback onCall;
  final VoidCallback onMessage;
  final VoidCallback onArrived;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final arrived = ride.status == RideStatus.arrivedAtPickup;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primaryLight,
                  backgroundImage: ride.customer.profileImageUrl != null
                      ? NetworkImage(ride.customer.profileImageUrl!)
                      : null,
                  child: ride.customer.profileImageUrl == null
                      ? Text(
                          ride.customer.name.isNotEmpty
                              ? ride.customer.name[0].toUpperCase()
                              : 'C',
                          style: const TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ride.customer.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        ride.pickupAddress,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: onCall,
                  icon: const Icon(Icons.call),
                ),
                IconButton.filledTonal(
                  onPressed: onMessage,
                  icon: const Icon(Icons.message_outlined),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Remaining',
                    value: state.routeUnavailable
                        ? '—'
                        : _km(state.remainingDistanceMeters),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'ETA',
                    value: state.routeUnavailable
                        ? '—'
                        : _mins(state.remainingDuration),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Earn',
                    value:
                        Formatters.currency(ride.estimatedCaptainEarningsInr),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Destination: ${ride.destinationAddress}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ),
            if (state.routeUnavailable)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  state.isRouteLoading
                      ? 'Loading route…'
                      : 'Route unavailable — use Navigate for external maps',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: AppColors.secondary),
                ),
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: RxButton(
                    label: 'Navigate',
                    variant: RxButtonVariant.outline,
                    icon: Icons.navigation_rounded,
                    onPressed: onNavigate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RxButton(
                    label: arrived ? 'Arrived' : 'Arrived at Pickup',
                    onPressed: arrived || state.isUpdating ? null : onArrived,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: state.isUpdating ? null : onCancel,
              child: Text(
                'Cancel Ride',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _km(double meters) {
    if (meters <= 0) return '—';
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  String _mins(Duration d) {
    if (d.inSeconds <= 0) return '—';
    final m = d.inMinutes;
    return m <= 0 ? '${d.inSeconds}s' : '$m min';
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleMedium),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
