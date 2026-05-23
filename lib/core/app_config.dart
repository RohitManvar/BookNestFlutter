/// Compile-time configuration injected via --dart-define.
///
/// Usage examples:
///   Dev:  flutter run --dart-define=ENV=dev --dart-define=RAZORPAY_KEY=rzp_test_xxx
///   Prod: flutter run --dart-define=ENV=prod --dart-define=RAZORPAY_KEY=rzp_live_xxx
///
/// VS Code launch.json example:
///   "args": ["--dart-define=ENV=dev", "--dart-define=RAZORPAY_KEY=rzp_test_xxx"]
class AppConfig {
  AppConfig._();

  /// Current environment: "dev" | "prod"
  static const String env = String.fromEnvironment('ENV', defaultValue: 'dev');

  static bool get isDev => env == 'dev';
  static bool get isProd => env == 'prod';

  /// Razorpay key — set to your real test/live key via --dart-define
  static const String razorpayKey = String.fromEnvironment(
    'RAZORPAY_KEY',
    defaultValue: 'rzp_test_placeholder_key',
  );

  /// App display name (can be overridden per environment)
  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'BookNest',
  );
}
