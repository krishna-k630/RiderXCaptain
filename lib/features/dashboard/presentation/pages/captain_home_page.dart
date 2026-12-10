import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../services/location/location_tracking_service.dart';
import '../../../../shared/widgets/rx_loading.dart';
import '../../../auth/domain/entities/driver.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../availability/domain/repositories/availability_repository.dart';
import '../../../availability/presentation/bloc/availability_bloc.dart';
import '../../../earnings/presentation/cubit/earnings_summary_cubit.dart';
import '../../../location/domain/repositories/location_repository.dart';
import '../../../location/presentation/bloc/location_tracking_bloc.dart';
import '../../../rides/presentation/bloc/ride_request_bloc.dart';
import '../../../rides/presentation/widgets/incoming_ride_request_sheet.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../bloc/dashboard_bloc.dart';
import '../cubit/map_cubit.dart';
import '../widgets/availability_toggle_card.dart';
import '../widgets/earnings_summary_sheet.dart';

class CaptainHomePage extends StatelessWidget {
  const CaptainHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<AuthBloc>().state.session;
    final driver = session?.driver;
    if (driver == null) {
      return const Scaffold(body: RxLoading(message: 'Loading captain…'));
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<DashboardBloc>()
            ..add(DashboardStarted(driver: driver)),
        ),
        BlocProvider(
          create: (_) => sl<AvailabilityBloc>()
            ..add(AvailabilityHydrated(driver)),
        ),
        BlocProvider(create: (_) => sl<LocationTrackingBloc>()),
        BlocProvider(create: (_) => sl<MapCubit>()),
        BlocProvider(create: (_) => sl<EarningsSummaryCubit>()),
        BlocProvider(create: (_) => sl<RideRequestBloc>()),
      ],
      child: const _CaptainHomeView(),
    );
  }
}

class _CaptainHomeView extends StatefulWidget {
  const _CaptainHomeView();

  @override
  State<_CaptainHomeView> createState() => _CaptainHomeViewState();
}

class _CaptainHomeViewState extends State<_CaptainHomeView>
    with WidgetsBindingObserver {
  static const _fallbackCamera = CameraPosition(
    target: LatLng(20.5937, 78.9629), // India centroid until first GPS fix
    zoom: 4.5,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      context.read<MapCubit>().applyTheme(isDark: isDark);
      _refreshEarnings();
      _syncEligibility();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context
          .read<AvailabilityBloc>()
          .add(const AvailabilityPermissionsRechecked());
      final availability = context.read<AvailabilityBloc>().state;
      if (availability.isOnline) {
        context
            .read<LocationTrackingBloc>()
            .add(const LocationRefreshRequested());
      }
      _syncEligibility();
    }
  }

  RideEligibility _buildEligibility() {
    final auth = context.read<AuthBloc>().state;
    final availability = context.read<AvailabilityBloc>().state;
    final location = context.read<LocationTrackingBloc>().state;
    final rideRequest = context.read<RideRequestBloc>().state;
    final permissionOk =
        availability.permission == LocationPermissionPhase.whileInUse ||
            availability.permission == LocationPermissionPhase.always ||
            location.sample != null;

    return RideEligibility(
      isAuthenticated: auth.status == AuthStatus.authenticated,
      isApproved: auth.session?.driver.approvalStatus.canGoOnline == true,
      isOnline: availability.status == CaptainAvailabilityStatus.online,
      hasGpsFix: location.sample?.isValidCoordinate == true,
      hasLocationPermission: permissionOk,
      hasActiveRide: rideRequest.assignedRide != null ||
          availability.status == CaptainAvailabilityStatus.onRide ||
          availability.status == CaptainAvailabilityStatus.busy,
    );
  }

  void _syncEligibility() {
    context
        .read<RideRequestBloc>()
        .add(RideRequestEligibilityUpdated(_buildEligibility()));
  }

  void _refreshEarnings() {
    final driver = context.read<AuthBloc>().state.session?.driver;
    if (driver == null) return;
    final duration = context.read<AvailabilityBloc>().state.onlineDuration;
    context.read<EarningsSummaryCubit>().load(
          driverId: driver.id,
          onlineDuration: duration,
        );
    context.read<DashboardBloc>().add(
          DashboardRefreshed(onlineDuration: duration),
        );
  }

  Future<void> _goOnline() async {
    final session = context.read<AuthBloc>().state.session;
    context.read<AvailabilityBloc>().add(
          AvailabilityGoOnlineRequested(
            driver: session?.driver,
            accessToken: session?.accessToken,
          ),
        );
  }

  void _goOffline() {
    context.read<RideRequestBloc>().add(const RideRequestListeningStopped());
    context.read<AvailabilityBloc>().add(const AvailabilityGoOfflineRequested());
    context.read<LocationTrackingBloc>().add(const LocationTrackingStopped());
  }

  Future<void> _openSettings() async {
    final permission = context.read<AvailabilityBloc>().state.permission;
    final repo = sl<LocationRepository>();
    if (permission == LocationPermissionPhase.serviceDisabled) {
      await repo.openLocationSettings();
    } else {
      await repo.openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final driver = context.watch<AuthBloc>().state.session?.driver;

    return MultiBlocListener(
      listeners: [
        BlocListener<AvailabilityBloc, AvailabilityState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: (context, state) {
            final d = driver;
            if (d == null) return;
            final category =
                context.read<DashboardBloc>().state.snapshot?.vehicleCategory;
            if (state.status == CaptainAvailabilityStatus.online) {
              context.read<LocationTrackingBloc>().add(
                    LocationTrackingStarted(
                      driverId: d.id,
                      mode: LocationTrackingMode.onlineWaiting,
                      vehicleCategory: category,
                    ),
                  );
              context.read<RideRequestBloc>().add(
                    RideRequestListeningStarted(
                      driverId: d.id,
                      vehicleCategory: category,
                      eligibility: _buildEligibility().copyWith(
                        isOnline: true,
                        hasActiveRide: false,
                      ),
                    ),
                  );
            }
            if (state.status == CaptainAvailabilityStatus.offline) {
              context
                  .read<LocationTrackingBloc>()
                  .add(const LocationTrackingStopped());
              context
                  .read<RideRequestBloc>()
                  .add(const RideRequestListeningStopped());
              context.read<MapCubit>().clearRideOverlays();
            }
            _syncEligibility();
            _refreshEarnings();
          },
        ),
        BlocListener<LocationTrackingBloc, LocationTrackingState>(
          listenWhen: (p, c) => p.sample != c.sample,
          listener: (context, state) {
            final sample = state.sample;
            if (sample == null) return;
            context.read<MapCubit>().updateCaptainLocation(
                  sample: sample,
                  category: state.vehicleCategory ??
                      context
                          .read<DashboardBloc>()
                          .state
                          .snapshot
                          ?.vehicleCategory,
                );
            _syncEligibility();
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
        BlocListener<RideRequestBloc, RideRequestState>(
          listenWhen: (p, c) =>
              p.current != c.current ||
              p.pickupRoute != c.pickupRoute ||
              p.tripRoute != c.tripRoute ||
              p.phase != c.phase,
          listener: (context, state) {
            final map = context.read<MapCubit>();
            if (state.current != null) {
              map.showIncomingRequestOverlay(
                pickup: state.current!.pickup,
                destination: state.current!.destination,
                stops: state.current!.stops.map((s) => s.location).toList(),
                pickupRoute: state.pickupRoute,
                tripRoute: state.tripRoute,
              );
            } else if (state.phase != RideRequestPhase.assigned) {
              map.clearRideOverlays();
            }

            if (state.phase == RideRequestPhase.assigned &&
                state.assignedRide != null) {
              context.read<AvailabilityBloc>().add(
                    const AvailabilityEngagementChanged(
                      CaptainAvailabilityStatus.onRide,
                    ),
                  );
              context
                  .read<RideRequestBloc>()
                  .add(const RideRequestListeningStopped());
              final ride = state.assignedRide!;
              context.go(RoutePaths.pickupNavigation, extra: ride);
            }

            if (state.statusMessage != null &&
                state.phase == RideRequestPhase.idle) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.statusMessage!)),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        body: Stack(
          children: [
            BlocBuilder<MapCubit, MapState>(
              builder: (context, mapState) {
                return GoogleMap(
                  initialCameraPosition: _fallbackCamera,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  compassEnabled: true,
                  mapToolbarEnabled: false,
                  style: mapState.mapStyleJson,
                  markers: mapState.markers,
                  polylines: mapState.polylines,
                  onMapCreated: (controller) {
                    context.read<MapCubit>().onMapCreated(controller);
                  },
                  onCameraMoveStarted: () {
                    context.read<MapCubit>().onCameraMoveStartedByUser();
                  },
                );
              },
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  children: [
                    _TopBar(
                      name: driver?.displayName ?? 'Captain',
                      onNotifications: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Notifications arrive with Phase 6 / FCM integration.',
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    BlocBuilder<LocationTrackingBloc, LocationTrackingState>(
                      builder: (context, loc) {
                        return _AddressChip(
                          address: loc.address,
                          warning: loc.addressWarning,
                          onRefresh: () => context
                              .read<LocationTrackingBloc>()
                              .add(const LocationRefreshRequested()),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    BlocBuilder<AvailabilityBloc, AvailabilityState>(
                      builder: (context, state) {
                        return AvailabilityToggleCard(
                          state: state,
                          onGoOnline: _goOnline,
                          onGoOffline: _goOffline,
                          onOpenSettings: _openSettings,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 18,
              bottom: 248,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.read<MapCubit>().enableFollow(),
                  borderRadius: BorderRadius.circular(18),
                  child: Ink(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: Theme.of(context)
                          .colorScheme
                          .surface
                          .withValues(alpha: 0.96),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.my_location_rounded,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: BlocBuilder<RideRequestBloc, RideRequestState>(
                builder: (context, rideState) {
                  if (rideState.hasIncoming) {
                    return IncomingRideRequestSheet(
                      state: rideState,
                      onAccept: () => context
                          .read<RideRequestBloc>()
                          .add(const RideRequestAcceptPressed()),
                      onDecline: () => context
                          .read<RideRequestBloc>()
                          .add(const RideRequestDeclinePressed()),
                    );
                  }
                  return BlocBuilder<EarningsSummaryCubit, EarningsSummaryState>(
                    builder: (context, earnings) {
                      final dash =
                          context.watch<DashboardBloc>().state.snapshot;
                      return EarningsSummarySheet(
                        summary: earnings.summary,
                        rating: dash?.rating ?? driver?.rating ?? 0,
                        acceptanceRate: dash?.acceptanceRate ?? 0,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.name, required this.onNotifications});

  final String name;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: (isDark ? AppColors.darkSurface : Colors.white)
            .withValues(alpha: 0.92),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : Colors.white.withValues(alpha: 0.75),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'C',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting(),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                Text(
                  name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Material(
            color: AppColors.secondary.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onNotifications,
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: Color(0xFF8A5A12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _AddressChip extends StatelessWidget {
  const _AddressChip({
    required this.address,
    required this.onRefresh,
    this.warning,
  });

  final String? address;
  final String? warning;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasAddress = address?.isNotEmpty == true;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.darkSurface : Colors.white)
            .withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : Colors.white.withValues(alpha: 0.75),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.near_me_rounded,
              color: AppColors.primaryDark,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current location',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                Text(
                  hasAddress ? address! : 'Fetching current address…',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (warning != null)
                  Text(
                    warning!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.secondary,
                        ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRefresh,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.primaryDark,
            ),
            icon: const Icon(Icons.refresh_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
