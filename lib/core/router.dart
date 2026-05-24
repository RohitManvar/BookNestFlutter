import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/login.dart';
import '../auth/register.dart';
import '../pages/home.dart';
import '../pages/landing.dart';
import '../pages/onboarding.dart';
import '../pages/details.dart';
import '../pages/pdfreader.dart';
import '../pages/search.dart';
import '../pages/reviews_page.dart';
import '../pages/stats_page.dart';
import '../pages/diary_list_page.dart';
import '../pages/diary_editor_page.dart';
import '../pages/diary_detail_page.dart';
import '../repositories/auth_repository.dart';

// ── Route name constants ─────────────────────────────────────────────────────

class Routes {
  Routes._();
  static const splash = '/';
  static const landing = '/landing';
  static const login = '/login';
  static const register = '/register';
  static const onboarding = '/onboarding';
  static const home = '/home';

  static String bookDetailPath(String bookId) => '/home/book/$bookId';
  static String pdfReaderPath(String bookId) => '/home/reader/$bookId';
  static String reviewsPath(String bookId) => '/home/reviews/$bookId';
  static String get searchPath => '/home/search';
  static String get statsPath => '/home/stats';
  static String get diaryPath => '/home/diary';
  static String get diaryNewPath => '/home/diary/new';
  static String diaryDetailPath(String id) => '/home/diary/$id';
  static String diaryEditPath(String id) => '/home/diary/edit/$id';
}

// ── Router provider ──────────────────────────────────────────────────────────

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: _AuthStateListenable(ref),
    redirect: (context, state) async {
      final user = authState.value;
      final isLoggedIn = user != null;
      final isAuthRoute =
          state.matchedLocation == Routes.login ||
          state.matchedLocation == Routes.register;

      final isLanding = state.matchedLocation == Routes.landing;
      if (!isLoggedIn && !isAuthRoute && !isLanding) return Routes.landing;
      if (isLoggedIn && (isAuthRoute || isLanding)) return Routes.home;

      // On splash, decide onboarding vs home
      if (isLoggedIn && state.matchedLocation == Routes.splash) {
        final prefs = await SharedPreferences.getInstance();
        final done = prefs.getBool('onboarding_complete') ?? false;
        return done ? Routes.home : Routes.onboarding;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: Routes.landing,
        builder: (_, _) => const LandingPage(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.register,
        builder: (_, _) => const SignUpScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingPage(),
      ),
      GoRoute(
        path: Routes.home,
        builder: (_, _) => const HomePage(),
        routes: [
          GoRoute(
            path: 'search',
            builder: (_, _) => const SearchPage(),
          ),
          GoRoute(
            path: 'stats',
            builder: (_, _) => const StatsPage(),
          ),
          GoRoute(
            path: 'book/:bookId',
            builder: (context, state) {
              final bookId = state.pathParameters['bookId']!;
              final bookData = state.extra as Map<String, dynamic>? ?? {};
              return BookDetailPage(bookId: bookId, bookData: bookData);
            },
          ),
          GoRoute(
            path: 'reader/:bookId',
            builder: (context, state) {
              final bookId = state.pathParameters['bookId']!;
              final extra = state.extra as Map<String, dynamic>? ?? {};
              return PDFReaderScreen(
                bookId: bookId,
                pdfUrl: extra['pdfUrl'] as String? ?? '',
                title: extra['title'] as String? ?? 'Book',
                localPath: extra['localPath'] as String?,
              );
            },
          ),
          GoRoute(
            path: 'reviews/:bookId',
            builder: (context, state) {
              final bookId = state.pathParameters['bookId']!;
              final extra = state.extra as Map<String, dynamic>? ?? {};
              return ReviewsPage(
                bookId: bookId,
                bookTitle: extra['bookTitle'] as String? ?? '',
              );
            },
          ),
          GoRoute(
            path: 'diary',
            builder: (_, _) => const DiaryListPage(),
          ),
          GoRoute(
            path: 'diary/new',
            builder: (_, _) => const DiaryEditorPage(),
          ),
          GoRoute(
            path: 'diary/edit/:entryId',
            builder: (context, state) {
              final entryId = state.pathParameters['entryId']!;
              return DiaryEditorPage(entryId: entryId);
            },
          ),
          GoRoute(
            path: 'diary/:entryId',
            builder: (context, state) {
              final entryId = state.pathParameters['entryId']!;
              return DiaryDetailPage(entryId: entryId);
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});

// ── Listenable that triggers router refresh on auth changes ──────────────────

class _AuthStateListenable extends ChangeNotifier {
  _AuthStateListenable(Ref ref) {
    ref.listen(authStateProvider, (_, _) => notifyListeners());
  }
}
