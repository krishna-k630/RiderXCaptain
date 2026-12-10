import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/rx_button.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class AccountRestrictedPage extends StatelessWidget {
  const AccountRestrictedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Icon(Icons.gpp_bad_outlined, size: 72, color: AppColors.error),
              const SizedBox(height: 20),
              Text(
                'Account restricted',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Your captain account is suspended. Online availability and ride requests are blocked until RideX support restores access.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              RxButton(
                label: 'Contact support',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Support workflow arrives in a later phase.'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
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
  }
}
