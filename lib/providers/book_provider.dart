import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/book.dart';
import '../models/book_text.dart';
import '../repositories/book_repository.dart';

export '../models/book.dart';

final booksProvider = FutureProvider<List<Book>>(
  (ref) => ref.watch(bookRepositoryProvider).fetchBooks(),
);

/// Looks a book up by id. Null while the catalogue loads or if it is missing.
final bookProvider = Provider.family<Book?, String>((ref, id) {
  final books = ref.watch(booksProvider).value ?? const <Book>[];
  return books.where((b) => b.id == id).firstOrNull;
});

final bookTextProvider = FutureProvider.autoDispose.family<BookText, Book>(
  (ref, book) => ref.watch(bookRepositoryProvider).fetchText(book),
);
