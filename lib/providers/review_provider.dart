import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/review_repository.dart';

export '../repositories/review_repository.dart';

final reviewsProvider = FutureProvider.family<List<BookReview>, String>(
  (ref, bookId) => ref.watch(reviewRepositoryProvider).fetchReviews(bookId),
);
