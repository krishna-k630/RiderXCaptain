import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../services/location/location_tracking_service.dart';
import '../../../../shared/widgets/rx_button.dart';
import '../../../availability/domain/repositories/availability_repository.dart';
import '../../../availability/presentation/bloc/availability_bloc.dart';

class AvailabilityToggleCard extends StatelessWidget {
  const AvailabilityToggleCard({
    super.key,
    required this.state,
    required this.onGoOnline,
    required this.onGoOffline,
    required this.onOpenSettings,
  });

  final AvailabilityState state;
  final VoidCallback onGoOnline;
  final VoidCallback onGoOffline;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final online = state.isOnline;
    final onRide = state.status == CaptainAvailabilityStatus.onRide ||
        state.status == CaptainAvailabilityStatus.busy;
    final busy = state.status == CaptainAvailabilityStatus.checkingPermissions ||
        state.status == CaptainAvailabilityStatus.connecting;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final statusColor = onRide
        ? AppColors.busy
        : online
            ? AppColors.online
            : AppColors.offline;

    final title = onRide
        ? 'On a ride'
        : online
            ? 'You are online'
            : busy
                ? 'Getting ready…'
                : 'You are offline';

    final subtitle = onRide
        ? 'Finish or cancel the active ride to go offline'
        : online
            ? 'Listening for nearby requests · ${_format(state.onlineDuration)}'
            : busy
                ? 'Checking location and permissions'
                : 'Go online when you are ready to accept rides';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: online || onRide
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: online
                    ? [
                        const Color(0xFF0B6E78),
                        AppColors.primary,
                        const Color(0xFF12A3A0),
                      ]
                    : [
                        const Color(0xFF8A5A12),
                        AppColors.busy,
                      ],
              )
            : null,
        color: online || onRide
            ? null
            : (isDark ? AppColors.darkSurface : Colors.white)
                .withValues(alpha: 0.94),
        border: Border.all(
          color: online || onRide
              ? Colors.white.withValues(alpha: 0.14)
              : (isDark ? AppColors.darkBorder : Colors.white.withValues(alpha: 0.7)),
        ),
        boxShadow: [
          BoxShadow(
            color: (online ? AppColors.primaryDark : Colors.black)
                .withValues(alpha: online ? 0.28 : 0.08),
            blurRadius: online ? 28 : 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.isDemoLocal) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: (online ? Colors.white : AppColors.secondary)
                    .withValues(alpha: online ? 0.14 : 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.science_outlined,
                    size: 16,
                    color: online ? Colors.white : AppColors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Demo availability — not visible to customers yet',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: online
                                ? Colors.white.withValues(alpha: 0.92)
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: online || onRide
                      ? Colors.white.withValues(alpha: 0.16)
                      : statusColor.withValues(alpha: 0.14),
                ),
                child: Icon(
                  onRide
                      ? Icons.directions_car_filled_rounded
                      : online
                          ? Icons.wifi_tethering_rounded
                          : Icons.wifi_tethering_off_rounded,
                  color: online || onRide ? Colors.white : statusColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: online || onRide ? Colors.white : statusColor,
                            boxShadow: online
                                ? [
                                    BoxShadow(
                                      color: Colors.white.withValues(alpha: 0.7),
                                      blurRadius: 8,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: online || onRide
                                      ? Colors.white
                                      : null,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: online || onRide
                                ? Colors.white.withValues(alpha: 0.82)
                                : AppColors.textSecondary,
                            height: 1.3,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Transform.scale(
                scale: 1.05,
                child: Switch.adaptive(
                  value: online || onRide,
                  activeThumbColor: Colors.white,
                  activeTrackColor: Colors.white.withValues(alpha: 0.35),
                  onChanged: busy || onRide
                      ? null
                      : (value) {
                          if (value) {
                            onGoOnline();
                          } else {
                            onGoOffline();
                          }
                        },
                ),
              ),
            ],
          ),
          if (state.errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.errorMessage!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: online ? Colors.white : AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (state.permission ==
                          LocationPermissionPhase.deniedForever ||
                      state.permission ==
                          LocationPermissionPhase.serviceDisabled) ...[
                    const SizedBox(height: 10),
                    RxButton(
                      label: 'Open settings',
                      height: 44,
                      onPressed: onOpenSettings,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _format(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
