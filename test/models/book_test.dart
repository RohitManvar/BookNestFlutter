import 'package:flutter_test/flutter_test.dart';
import 'package:booknest/models/book.dart';

void main() {
  group('Book.fromMap', () {
    test('parses complete map correctly', () {
      final book = Book.fromMap('b1', {
        'title': 'Test Book',
        'author': 'Test Author',
        'category': 'Fiction',
        'coverUrl': 'https://example.com/cover.jpg',
        'pdfUrl': 'https://example.com/book.pdf',
        'description': 'A test book.',
        'isFree': true,
        'price': 9.99,
        'listPrice': 14.99,
        'rating': 4.5,
        'reviews': 100,
        'pages': 300,
        'publisher': 'Test Publisher',
        'isbn': '123-456',
        'language': 'English',
        'releaseDate': '2024-01-01',
        'readTime': '5h',
        'series': 'Test Series',
      });

      expect(book.id, 'b1');
      expect(book.title, 'Test Book');
      expect(book.author, 'Test Author');
      expect(book.isFree, isTrue);
      expect(book.price, 9.99);
      expect(book.rating, 4.5);
      expect(book.pages, 300);
    });

    test('falls back to defaults on missing fields', () {
      final book = Book.fromMap('b2', {});

      expect(book.title, 'Unknown Title');
      expect(book.author, 'Unknown Author');
      expect(book.category, 'Uncategorized');
      expect(book.isFree, isFalse);
      expect(book.price, 0.0);
      expect(book.rating, 0.0);
      expect(book.pages, 0);
    });

    test('parses isFree from string "true"', () {
      final book = Book.fromMap('b3', {'isFree': 'true'});
      expect(book.isFree, isTrue);
    });

    test('parses price from string', () {
      final book = Book.fromMap('b4', {'price': '12.50'});
      expect(book.price, 12.50);
    });

    test('parses price from int', () {
      final book = Book.fromMap('b5', {'price': 10});
      expect(book.price, 10.0);
    });

    test('parses pages from string', () {
      final book = Book.fromMap('b6', {'pages': '250'});
      expect(book.pages, 250);
    });

    test('handles null price gracefully', () {
      final book = Book.fromMap('b7', {'price': null});
      expect(book.price, 0.0);
    });
  });

  group('Book immutability (copyWith)', () {
    test('copyWith returns new instance with updated field', () {
      final original = Book.fromMap('b1', {'title': 'Old Title'});
      final updated = original.copyWith(title: 'New Title');

      expect(updated.title, 'New Title');
      expect(original.title, 'Old Title');
      expect(updated.id, original.id);
    });

    test('two books with same data are equal', () {
      final a = Book.fromMap('b1', {'title': 'Same'});
      final b = Book.fromMap('b1', {'title': 'Same'});
      expect(a, equals(b));
    });
  });

  group('Book.fromJson / toJson round-trip', () {
    test('round-trips through json', () {
      final original = Book.fromMap('b1', {
        'title': 'Round Trip',
        'author': 'Author',
        'category': 'Fiction',
        'coverUrl': 'https://cover.jpg',
        'isFree': false,
        'price': 5.99,
        'pages': 200,
        'rating': 4.0,
        'reviews': 50,
      });

      final json = original.toJson();
      final restored = Book.fromJson(json);

      expect(restored.title, original.title);
      expect(restored.price, original.price);
      expect(restored.pages, original.pages);
    });
  });
}
