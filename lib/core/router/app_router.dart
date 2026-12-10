import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/approval/presentation/pages/account_restricted_page.dart';
import '../../features/approval/presentation/pages/approval_status_page.dart';
import '../../features/auth/domain/entities/driver.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/otp_page.dart';
import '../../features/onboarding/presentation/bloc/onboarding_cubit.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/registration/presentation/pages/registration_shell_page.dart';
import '../../features/registration/presentation/pages/registration_success_page.dart';
import '../../features/rides/domain/entities/active_ride.dart';
import '../../features/rides/presentation/pages/pickup_navigation_page.dart';
import '../../features/shell/presentation/pages/captain_shell_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../constants/app_constants.dart';
import 'captain_destination.dart';

class AppRouter {
  AppRouter({
    required AuthBloc authBloc,
    required OnboardingCubit onboardingCubit,
  })  : _authBloc = authBloc,
        _onboardingCubit = onboardingCubit;

  final AuthBloc _authBloc;
  final OnboardingCubit _onboardingCubit;

  late final GoRouter router = GoRouter(
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: false,
    refreshListenable: GoRouterRefreshStream([
      _authBloc.stream,
      _onboardingCubit.stream,
    ]),
    redirect: (context, state) {
      final auth = _authBloc.state;
      final onboarding = _onboardingCubit.state;
      final location = state.matchedLocation;

      final isSplash = location == RoutePaths.splash;
      final isOnboarding = location == RoutePaths.onboarding;
      final isAuthRoute =
          location == RoutePaths.login || location == RoutePaths.otp;

      // Splash owns its own exit navigation.
      if (isSplash) return null;

      // Wait until onboarding preference is loaded.
      if (!onboarding.loaded) return RoutePaths.splash;

      // Gate: unfinished onboarding can only stay on /onboarding.
      if (!onboarding.completed) {
        return isOnboarding ? null : RoutePaths.onboarding;
      }

      // Finished onboarding should leave the onboarding screens.
      if (isOnboarding) {
        return auth.status == AuthStatus.authenticated
            ? destinationForDriver(auth.session?.driver)
            : RoutePaths.login;
      }

      if (auth.status != AuthStatus.authenticated) {
        if (isAuthRoute) return null;
        return RoutePaths.login;
      }

      final driver = auth.session?.driver;
      final destination = destinationForDriver(driver);

      // Authenticated users leaving auth screens.
      if (isAuthRoute) return destination;

      final isRegistrationFlow = location == RoutePaths.registration ||
          location == RoutePaths.registrationSuccess;
      final isApproval = location == RoutePaths.approval;
      final isRestricted = location == RoutePaths.accountRestricted;
      final isHome = location == RoutePaths.home;

      if (driver == null) return RoutePaths.login;

      if (driver.approvalStatus.isRestricted) {
        return isRestricted ? null : RoutePaths.accountRestricted;
      }

      if (driver.approvalStatus.isApproved) {
        if (isHome || location.startsWith('/home')) return null;
        // Allow approved captains to leave gated flows.
        if (isRegistrationFlow || isApproval || isRestricted) {
          return RoutePaths.home;
        }
        return null;
      }

      if (driver.approvalStatus.needsRegistration ||
          driver.approvalStatus == ApprovalStatus.notStarted) {
        if (isRegistrationFlow) return null;
        return RoutePaths.registration;
      }

      if (driver.approvalStatus.isPendingReview ||
          driver.approvalStatus.needsCorrection) {
        if (isApproval || location == RoutePaths.registrationSuccess) {
          return null;
        }
        // Allow returning to registration only for correction flows.
        if (driver.approvalStatus.needsCorrection &&
            location == RoutePaths.registration) {
          return null;
        }
        return RoutePaths.approval;
      }

      if (isHome) return destination;
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => RoutePaths.splash,
      ),
      GoRoute(
        path: RoutePaths.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RoutePaths.otp,
        builder: (context, state) => const OtpPage(),
      ),
      GoRoute(
        path: RoutePaths.registration,
        builder: (context, state) => const RegistrationShellPage(),
      ),
      GoRoute(
        path: RoutePaths.registrationSuccess,
        builder: (context, state) => const RegistrationSuccessPage(),
      ),
      GoRoute(
        path: RoutePaths.approval,
        builder: (context, state) => const ApprovalStatusPage(),
      ),
      GoRoute(
        path: RoutePaths.accountRestricted,
        builder: (context, state) => const AccountRestrictedPage(),
      ),
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => const CaptainShellPage(),
      ),
      GoRoute(
        path: RoutePaths.pickupNavigation,
        builder: (context, state) {
          final ride = state.extra;
          if (ride is! ActiveRide) {
            return const Scaffold(
              body: Center(child: Text('Missing assigned ride')),
            );
          }
          return PickupNavigationPage(ride: ride);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            state.error?.toString() ?? 'Route not found: ${state.uri}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(List<Stream<dynamic>> streams) {
    for (final stream in streams) {
      _subscriptions.add(stream.listen((_) => notifyListeners()));
    }
  }

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }
}
