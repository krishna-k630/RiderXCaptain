class StorageKeys {
  const StorageKeys._();

  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String driverId = 'driver_id';
  static const String driverSession = 'driver_session';
  static const String onboardingCompleted = 'onboarding_completed';
  static const String themeMode = 'theme_mode';
  static const String activeRideId = 'active_ride_id';
  static const String registrationDraft = 'registration_draft';
  static const String registrationBankSecure = 'registration_bank_secure';
  static const String approvalApplication = 'approval_application';
}

class RoutePaths {
  const RoutePaths._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String home = '/home';
  static const String pickupNavigation = '/home/pickup';
  static const String registration = '/registration';
  static const String registrationSuccess = '/registration/success';
  static const String approval = '/approval';
  static const String accountRestricted = '/account-restricted';
}

class AppDurations {
  const AppDurations._();

  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);
  static const Duration pageTransition = Duration(milliseconds: 300);
}
