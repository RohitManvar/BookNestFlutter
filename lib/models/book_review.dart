import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_review.freezed.dart';
part 'book_review.g.dart';

@freezed
abstract class BookReview with _$BookReview {
  const factory BookReview({
    required String reviewId,
    required String userId,
    required String userName,
    required double rating,
    required String text,
    required String createdAt,
  }) = _BookReview;

  factory BookReview.fromJson(Map<String, dynamic> json) =>
      _$BookReviewFromJson(json);

  factory BookReview.fromMap(String key, Map<dynamic, dynamic> data) =>
      BookReview(
        reviewId: key,
        userId: data['userId']?.toString() ?? '',
        userName: data['userName']?.toString() ?? 'Anonymous',
        rating: (data['rating'] ?? 0).toDouble(),
        text: data['text']?.toString() ?? '',
        createdAt: data['createdAt']?.toString() ?? '',
      );
}
