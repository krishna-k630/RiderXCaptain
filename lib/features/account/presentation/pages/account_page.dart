import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/rx_button.dart';
import '../../../auth/domain/entities/driver.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../registration/presentation/widgets/status_badge.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final driver = state.session?.driver;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Account'),
            actions: [
              IconButton(
                onPressed: () => context.read<SettingsCubit>().toggleTheme(),
                icon: const Icon(Icons.brightness_6_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primaryLight,
                    child: Text(
                      (driver?.displayName.isNotEmpty ?? false)
                          ? driver!.displayName[0].toUpperCase()
                          : 'C',
                      style: const TextStyle(
                        fontSize: 28,
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driver?.displayName ?? 'Captain',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          driver?.mobileNumber ?? '',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        if (driver != null) ...[
                          const SizedBox(height: 8),
                          StatusBadge(status: driver.approvalStatus),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Registration & KYC'),
                subtitle: Text(driver?.approvalStatus.label ?? '-'),
                onTap: () {
                  if (driver == null) return;
                  if (driver.approvalStatus.needsRegistration) {
                    context.go(RoutePaths.registration);
                  } else {
                    context.go(RoutePaths.approval);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.two_wheeler_outlined),
                title: const Text('Vehicle details'),
                subtitle: const Text('Managed in registration profile'),
                onTap: () => context.go(RoutePaths.registration),
              ),
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: const Text('Rating'),
                subtitle: Text(
                  (driver?.rating ?? 0) > 0
                      ? driver!.rating.toStringAsFixed(2)
                      : 'No rides rated yet',
                ),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.help_outline),
                title: Text('Help & support'),
                subtitle: Text('Phase 6'),
              ),
              const SizedBox(height: 24),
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
        );
      },
    );
  }
}
