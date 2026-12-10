import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/rx_button.dart';
import '../../domain/entities/ride_enums.dart';
import '../../domain/entities/ride_request.dart';
import '../bloc/ride_request_bloc.dart';

class IncomingRideRequestSheet extends StatelessWidget {
  const IncomingRideRequestSheet({
    super.key,
    required this.state,
    required this.onAccept,
    required this.onDecline,
  });

  final RideRequestState state;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final request = state.current;
    if (request == null) return const SizedBox.shrink();

    final accepting = state.phase == RideRequestPhase.accepting;
    final seconds = state.remaining.inSeconds;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        decoration: BoxDecoration(
          color: (isDark ? AppColors.darkSurface : Colors.white)
              .withValues(alpha: 0.98),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.16),
              blurRadius: 28,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'New ride request',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                        Text(
                          'Tap Accept to claim this trip',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  _CountdownRing(
                    progress: state.countdownProgress,
                    seconds: seconds,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _CategoryBadge(label: request.vehicleCategory.label),
                  const SizedBox(width: 8),
                  _Pill(
                    icon: Icons.payments_outlined,
                    label: request.paymentMethod.label,
                  ),
                  const Spacer(),
                  Text(
                    Formatters.currency(request.estimatedCaptainEarningsInr),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _CustomerRow(request: request),
              const SizedBox(height: 14),
              _AddressRow(
                icon: Icons.radio_button_checked,
                iconColor: AppColors.primary,
                title: 'Pickup',
                subtitle: request.pickupAddress,
              ),
              const SizedBox(height: 10),
              _AddressRow(
                icon: Icons.location_on,
                iconColor: AppColors.secondary,
                title: 'Destination',
                subtitle: request.destinationAddress,
              ),
              if (request.stops.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '${request.stops.length} stop${request.stops.length == 1 ? '' : 's'} on the way',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: 'To pickup',
                      value: _km(request.distanceToPickupMeters),
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'Trip',
                      value: _km(request.estimatedTripDistanceMeters),
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'ETA',
                      value: _mins(request.estimatedTripDuration),
                    ),
                  ),
                ],
              ),
              if (state.routeUnavailable)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    'Route preview unavailable — distance estimates shown',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AppColors.secondary,
                        ),
                  ),
                ),
              if (state.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    state.errorMessage!,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.error),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: RxButton(
                      label: 'Decline',
                      variant: RxButtonVariant.outline,
                      onPressed: accepting ? null : onDecline,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: RxButton(
                      label: accepting ? 'Accepting…' : 'Accept',
                      isLoading: accepting,
                      onPressed: accepting ? null : onAccept,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Timeout ${AppConfig.rideRequestTimeoutSeconds}s · absolute expiry',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _km(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  String _mins(Duration d) {
    final m = d.inMinutes;
    if (m <= 0) return '${d.inSeconds}s';
    return '$m min';
  }
}

class _CountdownRing extends StatelessWidget {
  const _CountdownRing({required this.progress, required this.seconds});

  final double progress;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: AppColors.border,
            color: progress < 0.25 ? AppColors.error : AppColors.primary,
          ),
          Text(
            '$seconds',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({required this.request});

  final RideRequest request;

  @override
  Widget build(BuildContext context) {
    final customer = request.customer;
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.primaryLight,
          backgroundImage: customer.profileImageUrl != null
              ? NetworkImage(customer.profileImageUrl!)
              : null,
          child: customer.profileImageUrl == null
              ? Text(
                  customer.name.isNotEmpty ? customer.name[0].toUpperCase() : 'C',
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
                customer.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (customer.rating != null)
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        size: 16, color: AppColors.secondary),
                    const SizedBox(width: 2),
                    Text(
                      customer.rating!.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
            ],
          ),
        ),
        Text(
          Formatters.currency(request.estimatedTotalFareInr),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
      ],
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelMedium),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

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
