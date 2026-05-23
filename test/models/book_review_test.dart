import 'package:flutter_test/flutter_test.dart';
import 'package:booknest/models/book_review.dart';

void main() {
  group('BookReview.fromMap', () {
    test('parses complete map correctly', () {
      final review = BookReview.fromMap('user123', {
        'userId': 'user123',
        'userName': 'Alice',
        'rating': 4.5,
        'text': 'Great book!',
        'createdAt': '2024-01-15T10:00:00.000',
      });

      expect(review.reviewId, 'user123');
      expect(review.userName, 'Alice');
      expect(review.rating, 4.5);
      expect(review.text, 'Great book!');
    });

    test('falls back to defaults on missing fields', () {
      final review = BookReview.fromMap('uid', {});

      expect(review.userId, '');
      expect(review.userName, 'Anonymous');
      expect(review.rating, 0.0);
      expect(review.text, '');
    });

    test('converts int rating to double', () {
      final review = BookReview.fromMap('uid', {'rating': 4});
      expect(review.rating, 4.0);
    });
  });

  group('BookReview immutability', () {
    test('copyWith updates only specified fields', () {
      final original = BookReview.fromMap('uid', {
        'userId': 'uid',
        'userName': 'Bob',
        'rating': 3.0,
        'text': 'OK',
        'createdAt': '2024-01-01',
      });
      final updated = original.copyWith(rating: 5.0);

      expect(updated.rating, 5.0);
      expect(updated.userName, 'Bob');
      expect(original.rating, 3.0);
    });

    test('equality holds for identical data', () {
      final a = BookReview.fromMap('uid', {
        'userId': 'uid',
        'userName': 'Carol',
        'rating': 4.0,
        'text': 'Nice',
        'createdAt': '2024-01-01',
      });
      final b = BookReview.fromMap('uid', {
        'userId': 'uid',
        'userName': 'Carol',
        'rating': 4.0,
        'text': 'Nice',
        'createdAt': '2024-01-01',
      });
      expect(a, equals(b));
    });
  });
}
