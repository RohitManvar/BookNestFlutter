// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book_review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BookReview _$BookReviewFromJson(Map<String, dynamic> json) => _BookReview(
  reviewId: json['reviewId'] as String,
  userId: json['userId'] as String,
  userName: json['userName'] as String,
  rating: (json['rating'] as num).toDouble(),
  text: json['text'] as String,
  createdAt: json['createdAt'] as String,
);

Map<String, dynamic> _$BookReviewToJson(_BookReview instance) =>
    <String, dynamic>{
      'reviewId': instance.reviewId,
      'userId': instance.userId,
      'userName': instance.userName,
      'rating': instance.rating,
      'text': instance.text,
      'createdAt': instance.createdAt,
    };
