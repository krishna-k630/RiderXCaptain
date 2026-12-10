import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';

class RideXCaptainApp extends StatefulWidget {
  const RideXCaptainApp({
    super.key,
    required this.authBloc,
    required this.onboardingCubit,
  });

  final AuthBloc authBloc;
  final OnboardingCubit onboardingCubit;

  @override
  State<RideXCaptainApp> createState() => _RideXCaptainAppState();
}

class _RideXCaptainAppState extends State<RideXCaptainApp> {
  late final AppRouter _appRouter = AppRouter(
    authBloc: widget.authBloc,
    onboardingCubit: widget.onboardingCubit,
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settings) {
        return MaterialApp.router(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          routerConfig: _appRouter.router,
        );
      },
    );
  }
}
