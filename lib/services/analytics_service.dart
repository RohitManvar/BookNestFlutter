import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  // ── User ────────────────────────────────────────────────────────────────────

  Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
    await _crashlytics.setUserIdentifier(userId);
  }

  Future<void> clearUser() async {
    await _analytics.setUserId(id: null);
    await _crashlytics.setUserIdentifier('');
  }

  // ── Auth events ─────────────────────────────────────────────────────────────

  Future<void> logLogin() => _analytics.logLogin(loginMethod: 'email');

  Future<void> logSignUp() => _analytics.logSignUp(signUpMethod: 'email');

  // ── Book events ─────────────────────────────────────────────────────────────

  Future<void> logBookView({
    required String bookId,
    required String bookTitle,
    String? category,
  }) =>
      _analytics.logEvent(
        name: 'book_view',
        parameters: {
          'book_id': bookId,
          'book_title': bookTitle,
          if (category != null) 'category': category,
        },
      );

  Future<void> logBookRead({
    required String bookId,
    required String bookTitle,
  }) =>
      _analytics.logEvent(
        name: 'book_read_start',
        parameters: {'book_id': bookId, 'book_title': bookTitle},
      );

  Future<void> logBookDownload({
    required String bookId,
    required String bookTitle,
  }) =>
      _analytics.logEvent(
        name: 'book_download',
        parameters: {'book_id': bookId, 'book_title': bookTitle},
      );

  Future<void> logBookShared({
    required String bookId,
    required String bookTitle,
  }) =>
      _analytics.logShare(
        contentType: 'book',
        itemId: bookId,
        method: 'share_sheet',
      );

  // ── Purchase events ─────────────────────────────────────────────────────────

  Future<void> logPurchaseInitiated({
    required String bookId,
    required String bookTitle,
    required double price,
  }) =>
      _analytics.logEvent(
        name: 'purchase_initiated',
        parameters: {
          'book_id': bookId,
          'book_title': bookTitle,
          'price': price,
          'currency': 'INR',
        },
      );

  Future<void> logPurchaseSuccess({
    required String bookId,
    required String bookTitle,
    required double price,
    required String transactionId,
  }) =>
      _analytics.logPurchase(
        currency: 'INR',
        value: price,
        transactionId: transactionId,
        items: [
          AnalyticsEventItem(
            itemId: bookId,
            itemName: bookTitle,
            price: price,
          ),
        ],
      );

  Future<void> logPurchaseFailed({
    required String bookId,
    required String reason,
  }) =>
      _analytics.logEvent(
        name: 'purchase_failed',
        parameters: {'book_id': bookId, 'reason': reason},
      );

  // ── Search ──────────────────────────────────────────────────────────────────

  Future<void> logSearch(String query) =>
      _analytics.logSearch(searchTerm: query);

  // ── Error reporting ─────────────────────────────────────────────────────────

  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) =>
      _crashlytics.recordError(
        exception,
        stack,
        reason: reason,
        fatal: fatal,
      );

  void log(String message) => _crashlytics.log(message);
}
