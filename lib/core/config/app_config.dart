/// Application-wide configuration.
///
/// Sensitive values must be supplied via `--dart-define` / CI secrets /
/// native local properties. Never hardcode Google Maps credentials in Dart.
class AppConfig {
  const AppConfig._();

  static const String appName = 'RideX Captain';
  static const String packageName = 'com.innoitlabs.ridex.captain';
  static const String countryCode = '+91';
  static const String currencyCode = 'INR';
  static const String currencySymbol = '₹';
  static const String defaultLocale = 'en_IN';

  /// `development` | `staging` | `production`
  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://gps-tracking-9edc.onrender.com/',
  );

  /// Socket.IO base URL for realtime delivery tracking.
  /// Override with `--dart-define=SOCKET_URL=...`
  static const String socketUrl = String.fromEnvironment(
    'SOCKET_URL',
    defaultValue: 'https://gps-tracking-9edc.onrender.com/',
  );

  /// Demo authentication is enabled only outside production.
  static const bool _demoAuthDefine = bool.fromEnvironment(
    'DEMO_AUTH_ENABLED',
    defaultValue: true,
  );

  static bool get isProduction => environment == 'production';

  static bool get isDemoAuthEnabled => !isProduction && _demoAuthDefine;

  static const String demoOtp = String.fromEnvironment(
    'DEMO_OTP',
    defaultValue: '123456',
  );

  static const Duration otpResendCooldown = Duration(seconds: 30);
  static const Duration splashDuration = Duration(milliseconds: 2200);
  static const int otpLength = 6;
  static const int mobileNumberLength = 10;

  /// Online waiting GPS interval (seconds).
  static const int onlineLocationIntervalSeconds = 12;

  /// Active-ride GPS sample interval (seconds).
  static const int activeRideLocationIntervalSeconds = 4;

  /// Socket `delivery:location` emit interval (seconds).
  static const int deliveryLocationEmitIntervalSeconds = int.fromEnvironment(
    'DELIVERY_LOCATION_EMIT_SECONDS',
    defaultValue: 4,
  );

  static Duration get deliveryLocationEmitInterval =>
      Duration(seconds: deliveryLocationEmitIntervalSeconds);

  static const double staleLocationThresholdSeconds = 45;

  /// Active-ride GPS request interval (Android fused provider).
  static const int activeRideGpsIntervalMs = 1000;

  /// `delivery:location` cadence while moving / while stationary.
  static const int movingPublishIntervalMs = 1000;
  static const int stationaryPublishIntervalMs = 5000;

  /// Fixes worse than this are not published during an active ride.
  static const double publishMaxAccuracyMeters = 50;

  /// Implied speed above this (≈ 200 km/h) is a GPS jump, not movement.
  static const double maxPlausibleSpeedMps = 55;
  static const double minAcceptableAccuracyMeters = 80;

  /// Incoming ride request timeout (absolute expiry is stamped at creation).
  static const int rideRequestTimeoutSeconds = int.fromEnvironment(
    'RIDE_REQUEST_TIMEOUT_SECONDS',
    defaultValue: 20,
  );

  static Duration get rideRequestTimeout =>
      Duration(seconds: rideRequestTimeoutSeconds);

  /// Temporary backend test IDs (disable in production builds).
  static const bool useSocketTestIds = bool.fromEnvironment(
    'USE_SOCKET_TEST_IDS',
    defaultValue: true,
  );

  static const String socketTestOrderId = String.fromEnvironment(
    'SOCKET_TEST_ORDER_ID',
    defaultValue: '846287r2tugjw32u4527425462424',
  );

  static const String socketTestCustomerId = String.fromEnvironment(
    'SOCKET_TEST_CUSTOMER_ID',
    defaultValue: 'CUST_1',
  );

  static const String socketTestDeliveryPartnerId = String.fromEnvironment(
    'SOCKET_TEST_DELIVERY_PARTNER_ID',
    defaultValue: 'DP_101',
  );

  static bool get hasApiBaseUrl => apiBaseUrl.trim().isNotEmpty;
  static bool get hasSocketUrl => socketUrl.trim().isNotEmpty;
}
