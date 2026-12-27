import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_database.dart';
import '../models/book.dart';
import '../models/book_text.dart';

/// Overridden with [BundledBookRepository] in demo mode and in tests.
final bookRepositoryProvider = Provider<BookRepository>(
  (ref) => RemoteBookRepository(ref.watch(databaseProvider)),
);

abstract class BookRepository {
  Future<List<Book>> fetchBooks();

  Future<BookText> fetchText(Book book) async {
    final raw = await rootBundle.loadString(book.textAsset!, cache: false);
    return BookText.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static List<Book> parse(Map<String, Object?> data) {
    final books = [
      for (final e in data.entries)
        if (e.value is Map)
          Book.fromMap(e.key, Map<String, dynamic>.from(e.value as Map)),
    ];
    return books..sort((a, b) => a.title.compareTo(b.title));
  }
}

/// Reads the catalogue from the `books` node.
class RemoteBookRepository extends BookRepository {
  RemoteBookRepository(this._db);
  final AppDatabase _db;

  @override
  Future<List<Book>> fetchBooks() async =>
      BookRepository.parse(await _db.getMap('books'));
}

/// Reads the public-domain catalogue shipped with the app.
class BundledBookRepository extends BookRepository {
  @override
  Future<List<Book>> fetchBooks() async {
    final raw = await rootBundle.loadString('assets/catalog/books.json');
    return BookRepository.parse(jsonDecode(raw) as Map<String, dynamic>);
  }
}
