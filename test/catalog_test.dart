import 'dart:convert';
import 'dart:io';

import 'package:booknest/models/book_text.dart';
import 'package:booknest/repositories/book_repository.dart';
import 'package:booknest/widgets/book_cover.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the bundled catalogue: a typo there would only show up at runtime.
void main() {
  final books = BookRepository.parse(
    jsonDecode(File('assets/catalog/books.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  test('has books', () => expect(books, hasLength(12)));

  for (final b in books) {
    test('${b.title} is complete', () {
      expect(b.isFree, isTrue);
      expect(b.coverCredit, isNotEmpty);
      expect(File(b.coverAsset!).existsSync(), isTrue);
      final text = BookText.fromJson(
        jsonDecode(File(b.textAsset!).readAsStringSync())
            as Map<String, dynamic>,
      );
      expect(text.chapters, hasLength(b.chapters));
      expect(text.chapters.every((c) => c.length > 0), isTrue);
      // Cover titles are white, so the tint has to stay dark (4.5:1).
      expect(bookTint(b).computeLuminance(), lessThan(.183));
    });
  }
}
