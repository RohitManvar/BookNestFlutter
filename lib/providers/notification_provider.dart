import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/auth_repository.dart';
import '../services/notification_service.dart';

/// Watches auth state and saves/removes the FCM token automatically.
/// Consume this provider once at the app root (e.g. in MyApp.build) to activate it.
final notificationTokenSyncProvider = Provider<void>((ref) {
  final notificationService = ref.watch(notificationServiceProvider);
  final authAsync = ref.watch(authStateProvider);

  authAsync.whenData((user) {
    if (user != null) {
      notificationService.saveTokenForUser(user.uid);
    }
  });
});
