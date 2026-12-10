import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.background,
    ),
  );

  await configureDependencies();

  final authBloc = sl<AuthBloc>();
  final onboardingCubit = sl<OnboardingCubit>();
  final settingsCubit = sl<SettingsCubit>();

  await settingsCubit.load();
  await onboardingCubit.load();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<OnboardingCubit>.value(value: onboardingCubit),
        BlocProvider<SettingsCubit>.value(value: settingsCubit),
      ],
      child: RideXCaptainApp(
        authBloc: authBloc,
        onboardingCubit: onboardingCubit,
      ),
    ),
  );
}
