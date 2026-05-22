import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/book_repository.dart';

// Provider that fetches and caches books by category
final booksProvider = FutureProvider<Map<String, List<Map<String, dynamic>>>>((ref) async {
  final repository = ref.watch(bookRepositoryProvider);
  return repository.fetchBooksByCategory();
});

// A provider to fetch a single book by ID
final singleBookProvider = FutureProvider.family<Map<String, dynamic>?, String>((ref, bookId) async {
  final repository = ref.watch(bookRepositoryProvider);
  return repository.fetchBookById(bookId);
});
