import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/demo_banner.dart';
import '../../../../shared/widgets/rx_button.dart';
import '../../../auth/domain/entities/driver.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../registration/presentation/widgets/status_badge.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';

/// Temporary landing for approved captains until Phase 3 map dashboard.
class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final driver = state.session?.driver;
        final approved = driver?.approvalStatus.isApproved ?? false;
        return Scaffold(
          appBar: AppBar(
            title: const Text('RideX Captain'),
            actions: [
              IconButton(
                tooltip: 'Toggle theme',
                onPressed: () => context.read<SettingsCubit>().toggleTheme(),
                icon: const Icon(Icons.brightness_6_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DemoBanner(
                    message:
                        'Phase 2 complete — map dashboard & GPS arrive in Phase 3',
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Hello, ${driver?.displayName ?? 'Captain'}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    driver?.mobileNumber ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  if (driver != null) StatusBadge(status: driver.approvalStatus),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          approved
                              ? 'Approved captain'
                              : 'Approval required',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          approved
                              ? 'You can access the home workspace. Online availability and ride requests unlock with the Phase 3 dashboard.'
                              : 'Only approved captains can go online or receive ride requests.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (!approved)
                    RxButton(
                      label: 'View registration / approval',
                      onPressed: () {
                        final status = driver?.approvalStatus;
                        if (status == null || status.needsRegistration) {
                          context.go(RoutePaths.registration);
                        } else {
                          context.go(RoutePaths.approval);
                        }
                      },
                    ),
                  if (!approved) const SizedBox(height: 8),
                  RxButton(
                    label: 'Log out',
                    variant: RxButtonVariant.outline,
                    onPressed: () {
                      context.read<AuthBloc>().add(const AuthLogoutRequested());
                      context.go(RoutePaths.login);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
