import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';
import 'core/app_config.dart';
import 'core/app_database.dart';
import 'core/router.dart';
import 'firebase_options.dart';
import 'providers/notification_provider.dart';
import 'providers/settings_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/book_repository.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  if (!AppConfig.demo) await _startFirebase();

  runApp(
    ProviderScope(
      overrides: AppConfig.demo
          ? demoOverrides(prefs)
          : [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const BookNestApp(),
    ),
  );
}

/// Replaces every Firebase-backed dependency with an on-device one.
List<Override> demoOverrides(SharedPreferences prefs) => [
  demoModeProvider.overrideWithValue(true),
  sharedPreferencesProvider.overrideWithValue(prefs),
  databaseProvider.overrideWithValue(LocalDatabase(prefs)),
  authRepositoryProvider.overrideWithValue(DemoAuthRepository(prefs)),
  bookRepositoryProvider.overrideWithValue(BundledBookRepository()),
];

Future<void> _startFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Crashlytics and background messaging are not available on the web.
  if (kIsWeb) return;
  final crashlytics = FirebaseCrashlytics.instance;
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
  await NotificationService().initialize();
}

class BookNestApp extends ConsumerWidget {
  const BookNestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kIsWeb && !ref.watch(demoModeProvider)) {
      ref.watch(notificationTokenSyncProvider);
    }
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(settingsProvider.select((s) => s.themeMode)),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
