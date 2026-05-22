import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository();
});

class BookRepository {
  final _databaseRef = FirebaseDatabase.instance.ref("books");

  /// Fetches all books from the database and returns them as a Map
  /// organized by category.
  Future<Map<String, List<Map<String, dynamic>>>> fetchBooksByCategory() async {
    try {
      final snapshot = await _databaseRef.get();

      if (snapshot.exists) {
        final data = snapshot.value;
        if (data == null) return {};

        Map<String, List<Map<String, dynamic>>> categoryMap = {};
        if (data is Map) {
          data.forEach((key, value) {
            try {
              if (value is Map) {
                Map<String, dynamic> bookData = Map<String, dynamic>.from(value);
                bookData['bookId'] = key.toString();
                String category = bookData['category']?.toString() ?? 'Uncategorized';
                categoryMap.putIfAbsent(category, () => []).add(bookData);
              }
            } catch (e) {
              debugPrint("❌ Error processing book in repository: $e");
            }
          });
        }
        return categoryMap;
      }
      return {};
    } catch (e) {
      debugPrint("❌ Error fetching books: $e");
      throw Exception('Failed to load books: $e');
    }
  }

  /// Fetch a single book by ID
  Future<Map<String, dynamic>?> fetchBookById(String bookId) async {
    try {
      final snapshot = await _databaseRef.child(bookId).get();
      if (snapshot.exists && snapshot.value is Map) {
        Map<String, dynamic> data = Map<String, dynamic>.from(snapshot.value as Map);
        data['bookId'] = bookId;
        return data;
      }
      return null;
    } catch (e) {
      debugPrint("❌ Error fetching single book: $e");
      return null;
    }
  }
}
