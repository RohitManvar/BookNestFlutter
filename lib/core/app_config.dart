import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the app is running without a backend. Read this in the UI, not
/// [AppConfig.demo], so that tests can cover both modes.
final demoModeProvider = Provider<bool>((ref) => AppConfig.demo);

/// Compile-time configuration injected with --dart-define.
///
///   flutter run --dart-define=DEMO=true
///   flutter run --dart-define=ENV=prod --dart-define=RAZORPAY_KEY=rzp_live_xxx
class AppConfig {
  AppConfig._();

  static const String appName = 'BookNest';
  static const String version = '2.0.0';

  /// Current environment: "dev" | "prod"
  static const String env = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// Runs without Firebase: bundled catalogue, data stored on the device.
  static const bool demo = bool.fromEnvironment('DEMO');

  static const String razorpayKey = String.fromEnvironment('RAZORPAY_KEY');

  /// Checkout is only offered when a key was supplied for this build.
  static bool get paymentsEnabled => !demo && razorpayKey.isNotEmpty;
}
