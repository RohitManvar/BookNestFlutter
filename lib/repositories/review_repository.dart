import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository();
});

class BookReview {
  final String reviewId;
  final String userId;
  final String userName;
  final double rating;
  final String text;
  final String createdAt;

  BookReview({
    required this.reviewId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.text,
    required this.createdAt,
  });

  factory BookReview.fromMap(String key, Map data) {
    return BookReview(
      reviewId: key,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Anonymous',
      rating: (data['rating'] ?? 0).toDouble(),
      text: data['text'] ?? '',
      createdAt: data['createdAt'] ?? '',
    );
  }
}

class ReviewRepository {
  final _database = FirebaseDatabase.instance;

  /// Submit or update a review
  Future<void> submitReview({
    required String bookId,
    required String userId,
    required String userName,
    required double rating,
    required String text,
  }) async {
    try {
      await _database.ref('reviews/$bookId/$userId').set({
        'userId': userId,
        'userName': userName,
        'rating': rating,
        'text': text,
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint("❌ Error submitting review: $e");
      throw Exception("Failed to submit review: $e");
    }
  }

  /// Fetch all reviews for a book
  Future<List<BookReview>> fetchReviews(String bookId) async {
    try {
      final snapshot = await _database.ref('reviews/$bookId').get();
      if (snapshot.exists && snapshot.value is Map) {
        final map = snapshot.value as Map;
        return map.entries.map((e) => BookReview.fromMap(e.key, Map.from(e.value))).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // newest first
      }
      return [];
    } catch (e) {
      debugPrint("❌ Error fetching reviews: $e");
      return [];
    }
  }

  /// Get the current user's review for a book (if any)
  Future<BookReview?> getUserReview(String bookId, String userId) async {
    try {
      final snapshot = await _database.ref('reviews/$bookId/$userId').get();
      if (snapshot.exists && snapshot.value is Map) {
        return BookReview.fromMap(userId, Map.from(snapshot.value as Map));
      }
      return null;
    } catch (e) {
      debugPrint("❌ Error fetching user review: $e");
      return null;
    }
  }

  /// Delete a review
  Future<void> deleteReview(String bookId, String userId) async {
    try {
      await _database.ref('reviews/$bookId/$userId').remove();
    } catch (e) {
      debugPrint("❌ Error deleting review: $e");
      throw Exception("Failed to delete review: $e");
    }
  }

  /// Get average rating for a book
  Future<double> getAverageRating(String bookId) async {
    final reviews = await fetchReviews(bookId);
    if (reviews.isEmpty) return 0.0;
    final total = reviews.fold<double>(0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }
}
