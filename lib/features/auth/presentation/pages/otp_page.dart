import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/router/captain_destination.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/demo_banner.dart';
import '../../../../shared/widgets/rx_button.dart';
import '../../../../shared/widgets/rx_otp_input.dart';
import '../bloc/auth_bloc.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({super.key});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  String _otp = '';

  void _verify() {
    context.read<AuthBloc>().add(AuthOtpSubmitted(_otp));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.message != current.message,
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          context.go(destinationForDriver(state.session?.driver));
        }
        if (state.status == AuthStatus.failure && state.message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message!)));
        }
      },
      builder: (context, state) {
        final loading = state.status == AuthStatus.authenticating;
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.pop(),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DemoBanner(
                    message:
                        'Demo OTP: ${AppConfig.demoOtp} (blocked in production config)',
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Verify OTP',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enter the ${AppConfig.otpLength}-digit code sent to ${Formatters.maskedMobile(state.mobileNumber)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  RxOtpInput(
                    length: AppConfig.otpLength,
                    enabled: !loading,
                    onChanged: (value) => setState(() => _otp = value),
                    onCompleted: (value) {
                      setState(() => _otp = value);
                      _verify();
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text(
                        state.canResendOtp
                            ? "Didn't receive the code?"
                            : 'Resend in ${state.resendSecondsRemaining}s',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: state.canResendOtp && !loading
                            ? () => context
                                .read<AuthBloc>()
                                .add(const AuthOtpResendRequested())
                            : null,
                        child: const Text('Resend OTP'),
                      ),
                    ],
                  ),
                  const Spacer(),
                  RxButton(
                    label: 'Verify & continue',
                    isLoading: loading,
                    onPressed: loading || _otp.length != AppConfig.otpLength
                        ? null
                        : _verify,
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'RideX never asks for OTP outside this screen.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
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
