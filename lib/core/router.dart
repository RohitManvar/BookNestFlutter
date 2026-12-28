import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../auth/auth_page.dart';
import '../auth/onboarding_page.dart';
import '../auth/welcome_page.dart';
import '../models/diary_entry.dart';
import '../pages/book_page.dart';
import '../pages/discover_page.dart';
import '../pages/home_page.dart';
import '../pages/journal_entry_page.dart';
import '../pages/journal_page.dart';
import '../pages/library_page.dart';
import '../pages/profile_page.dart';
import '../pages/reader_page.dart';
import '../pages/recall_page.dart';
import '../pages/shell.dart';
import '../providers/settings_provider.dart';
import '../repositories/auth_repository.dart';
import '../widgets/common.dart';

class Routes {
  Routes._();
  static const splash = '/';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const onboarding = '/start';
  static const home = '/home';
  static const discover = '/discover';
  static const library = '/library';
  static const journal = '/journal';
  static const journalNew = '/journal/new';
  static const recall = '/journal/recall';
  static const profile = '/profile';
  static String book(String id) => '/book/$id';
  static String read(String id) => '/read/$id';
  static String journalEntry(String id) => '/journal/$id';
}

/// Where to send the reader, or null to stay. [location] is the full URI.
String? resolveRedirect({
  required bool authLoading,
  required bool signedIn,
  required bool onboarded,
  required Uri uri,
}) {
  const public = {Routes.welcome, Routes.login, Routes.register};
  final path = uri.path;
  final from = uri.queryParameters['from'];
  String keeping(String target) {
    final wanted =
        from ??
        (path == Routes.splash || public.contains(path)
            ? null
            : uri.toString());
    return wanted == null
        ? target
        : Uri(path: target, queryParameters: {'from': wanted}).toString();
  }

  if (authLoading) return path == Routes.splash ? null : keeping(Routes.splash);
  if (!signedIn) return public.contains(path) ? null : Routes.welcome;
  if (!onboarded) {
    return path == Routes.onboarding ? null : keeping(Routes.onboarding);
  }
  if (path == Routes.splash ||
      path == Routes.onboarding ||
      public.contains(path)) {
    // Only ever follow links inside the app.
    final safe = from != null && from.startsWith('/') && !public.contains(from);
    return safe ? from : Routes.home;
  }
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(
    settingsProvider.select((s) => s.onboarded),
    (_, _) => refresh.value++,
  );

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      return resolveRedirect(
        authLoading: auth.isLoading && !auth.hasValue,
        signedIn: auth.value != null,
        onboarded: ref.read(settingsProvider).onboarded,
        uri: state.uri,
      );
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const Scaffold()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomePage()),
      GoRoute(
        path: Routes.login,
        builder: (_, _) => const AuthPage(register: false),
      ),
      GoRoute(
        path: Routes.register,
        builder: (_, _) => const AuthPage(register: true),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingPage(),
      ),
      // Declared before the shell so these are not read as a tab, and before
      // "/journal/:id" so they are not read as an entry.
      GoRoute(
        path: Routes.journalNew,
        builder: (_, state) =>
            JournalEntryPage(draft: state.extra as DiaryEntry?),
      ),
      GoRoute(path: Routes.recall, builder: (_, _) => const RecallPage()),
      GoRoute(
        path: '/journal/:id',
        builder: (_, state) => JournalEntryPage(id: state.pathParameters['id']),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell),
        branches: [
          for (final (path, page) in const [
            (Routes.home, HomePage()),
            (Routes.discover, DiscoverPage()),
            (Routes.library, LibraryPage()),
            (Routes.journal, JournalPage()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => page)],
            ),
        ],
      ),
      GoRoute(path: Routes.profile, builder: (_, _) => const ProfilePage()),
      GoRoute(
        path: '/book/:id',
        builder: (_, state) => BookPage(
          id: state.pathParameters['id']!,
          coverTag: state.extra is String ? state.extra! as String : null,
        ),
      ),
      GoRoute(
        path: '/read/:id',
        // The book opens towards the reader.
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          transitionsBuilder: (context, animation, _, child) {
            final t = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final fade = FadeTransition(opacity: t, child: child);
            return MediaQuery.disableAnimationsOf(context)
                ? fade
                : ScaleTransition(
                    scale: Tween(begin: .94, end: 1.0).animate(t),
                    child: fade,
                  );
          },
          child: ReaderPage(id: state.pathParameters['id']!),
        ),
      ),
    ],
    errorBuilder: (context, _) => Scaffold(
      body: Notice(
        icon: LucideIcons.compass,
        title: 'Page not found',
        message: 'This link doesn’t lead anywhere in BookNest.',
        action: 'Go home',
        onAction: () => context.go(Routes.home),
      ),
    ),
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
