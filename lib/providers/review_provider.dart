import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/review_repository.dart';

/// Family provider that fetches reviews for a specific book
final reviewsProvider = FutureProvider.family<List<BookReview>, String>((ref, bookId) async {
  final repo = ref.read(reviewRepositoryProvider);
  return repo.fetchReviews(bookId);
});

/// Provider for average rating of a book
final averageRatingProvider = FutureProvider.family<double, String>((ref, bookId) async {
  final repo = ref.read(reviewRepositoryProvider);
  return repo.getAverageRating(bookId);
});
