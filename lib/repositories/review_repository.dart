import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_database.dart';
import '../models/book_review.dart';

export '../models/book_review.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>(
  (ref) => ReviewRepository(ref.watch(databaseProvider)),
);

class ReviewRepository {
  ReviewRepository(this._db);
  final AppDatabase _db;

  /// Each reader has one review per book; submitting again replaces it.
  Future<void> submitReview({
    required String bookId,
    required String userId,
    required String userName,
    required double rating,
    required String text,
  }) async {
    await _db.set('reviews/$bookId/$userId', {
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'text': text,
      'createdAt': DateTime.now().toIso8601String(),
    });
    // Lets account deletion find every review this reader wrote.
    await _db.set('users/$userId/reviewed/$bookId', true);
  }

  /// Newest first.
  Future<List<BookReview>> fetchReviews(String bookId) async {
    final data = await _db.getMap('reviews/$bookId');
    return [
      for (final e in data.entries)
        if (e.value is Map) BookReview.fromMap(e.key, e.value as Map),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> deleteReview(String bookId, String userId) async {
    await _db.remove('reviews/$bookId/$userId');
    await _db.remove('users/$userId/reviewed/$bookId');
  }
}
