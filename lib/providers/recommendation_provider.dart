import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'book_provider.dart';
import 'library_provider.dart';

/// A provider that generates personalized book recommendations
final recommendationProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final booksAsyncValue = ref.watch(booksProvider);
  final userData = ref.watch(userDataProvider);

  if (booksAsyncValue.value == null || userData.isLoading) {
    return [];
  }

  // Flatten the books categorized map into a single list
  List<Map<String, dynamic>> allBooks = [];
  for (var list in booksAsyncValue.value!.values) {
    allBooks.addAll(list);
  }

  // Remove exact duplicates
  final uniqueBooks = {for (var book in allBooks) book['bookId'] ?? book['id']: book}.values.toList();

  // Find user's favorite categories based on library
  final userOwnedBooks = uniqueBooks.where((book) => userData.library.contains(book['bookId']?.toString())).toList();
  
  Map<String, int> categoryFrequency = {};
  for (var book in userOwnedBooks) {
    final category = book['category']?.toString().toLowerCase();
    if (category != null && category.isNotEmpty) {
      categoryFrequency[category] = (categoryFrequency[category] ?? 0) + 1;
    }
  }

  // If the user has no books in library, just return Top Sellers as a default recommendation
  if (categoryFrequency.isEmpty) {
    final topSellers = uniqueBooks.where((book) => book['category']?.toString().toLowerCase() == 'top sellers').toList();
    topSellers.shuffle();
    return topSellers.take(5).toList();
  }

  // Sort categories by most frequently owned
  final sortedCategories = categoryFrequency.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  
  final topCategories = sortedCategories.take(2).map((e) => e.key).toList();

  // Filter books matching top categories that the user DOES NOT already own
  final recommendedBooks = uniqueBooks.where((book) {
    final category = book['category']?.toString().toLowerCase();
    final bookId = book['bookId']?.toString();
    return category != null && 
           topCategories.contains(category) && 
           !userData.library.contains(bookId);
  }).toList();

  // Sort by rating (highest first)
  recommendedBooks.sort((a, b) {
    final ratingA = double.tryParse(a['rating']?.toString() ?? '0') ?? 0;
    final ratingB = double.tryParse(b['rating']?.toString() ?? '0') ?? 0;
    return ratingB.compareTo(ratingA); // Descending
  });

  return recommendedBooks.take(5).toList();
});
