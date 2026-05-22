import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

class UserRepository {
  final _database = FirebaseDatabase.instance;

  /// Fetch all favorite books for a user
  Future<List<String>> fetchFavorites(String userId) async {
    try {
      final snapshot = await _database.ref('users/$userId/favorites').get();
      if (snapshot.exists && snapshot.value is Map) {
        return (snapshot.value as Map).keys.map((e) => e.toString()).toList();
      }
      return [];
    } catch (e) {
      debugPrint("❌ Error fetching favorites: $e");
      return [];
    }
  }

  /// Toggle favorite status for a book
  Future<bool> toggleFavorite(String userId, String bookId, bool isCurrentlyFavorite) async {
    try {
      final ref = _database.ref('users/$userId/favorites/$bookId');
      if (isCurrentlyFavorite) {
        await ref.remove();
        return false; // Now not favorite
      } else {
        await ref.set({'bookId': bookId, 'addedAt': DateTime.now().toIso8601String()});
        return true; // Now is favorite
      }
    } catch (e) {
      debugPrint("❌ Error toggling favorite: $e");
      throw Exception("Failed to update favorite: $e");
    }
  }

  /// Fetch all library books for a user
  Future<List<String>> fetchLibrary(String userId) async {
    try {
      final snapshot = await _database.ref('users/$userId/library').get();
      if (snapshot.exists && snapshot.value is Map) {
        return (snapshot.value as Map).keys.map((e) => e.toString()).toList();
      }
      return [];
    } catch (e) {
      debugPrint("❌ Error fetching library: $e");
      return [];
    }
  }

  /// Add a book to the library
  Future<void> addToLibrary(String userId, String bookId, {bool purchased = false, double price = 0.0}) async {
    try {
      await _database.ref('users/$userId/library/$bookId').set({
        'bookId': bookId,
        'addedAt': DateTime.now().toIso8601String(),
        'purchased': purchased,
        if (purchased) 'purchaseDate': DateTime.now().toIso8601String(),
        if (purchased) 'price': price,
      });
    } catch (e) {
      debugPrint("❌ Error adding to library: $e");
      throw Exception("Failed to add to library: $e");
    }
  }

  /// Remove a book from the library
  Future<void> removeFromLibrary(String userId, String bookId) async {
    try {
      await _database.ref('users/$userId/library/$bookId').remove();
    } catch (e) {
      debugPrint("❌ Error removing from library: $e");
      throw Exception("Failed to remove from library: $e");
    }
  }

  /// Save reading progress (last read page number)
  Future<void> saveReadingProgress(String userId, String bookId, int pageNumber) async {
    try {
      await _database.ref('users/$userId/progress/$bookId').set({
        'pageNumber': pageNumber,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint("❌ Error saving progress: $e");
    }
  }

  /// Get reading progress (last read page number)
  Future<int> getReadingProgress(String userId, String bookId) async {
    try {
      final snapshot = await _database.ref('users/$userId/progress/$bookId').get();
      if (snapshot.exists && snapshot.value is Map) {
        final data = snapshot.value as Map;
        return (data['pageNumber'] ?? 1) as int;
      }
      return 1; // Default to page 1
    } catch (e) {
      debugPrint("❌ Error getting progress: $e");
      return 1;
    }
  }

  /// Fetch all completed books for a user
  Future<List<String>> fetchCompletedBooks(String userId) async {
    try {
      final snapshot = await _database.ref('users/$userId/completed').get();
      if (snapshot.exists && snapshot.value is Map) {
        return (snapshot.value as Map).keys.map((e) => e.toString()).toList();
      }
      return [];
    } catch (e) {
      debugPrint("❌ Error fetching completed books: $e");
      return [];
    }
  }

  /// Fetch all reading progress (bookId -> pageNumber)
  Future<Map<String, int>> fetchAllProgress(String userId) async {
    try {
      final snapshot = await _database.ref('users/$userId/progress').get();
      if (snapshot.exists && snapshot.value is Map) {
        final data = snapshot.value as Map;
        Map<String, int> result = {};
        for (var entry in data.entries) {
          if (entry.value is Map) {
            result[entry.key.toString()] = (entry.value['pageNumber'] ?? 0) as int;
          }
        }
        return result;
      }
      return {};
    } catch (e) {
      debugPrint("❌ Error fetching all progress: $e");
      return {};
    }
  }

  /// Add a bookmark
  Future<void> addBookmark(String userId, String bookId, int pageNumber, String? note) async {
    try {
      await _database.ref('users/$userId/bookmarks/$bookId/$pageNumber').set({
        'pageNumber': pageNumber,
        'note': note ?? '',
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint("❌ Error adding bookmark: $e");
    }
  }

  /// Remove a bookmark
  Future<void> removeBookmark(String userId, String bookId, int pageNumber) async {
    try {
      await _database.ref('users/$userId/bookmarks/$bookId/$pageNumber').remove();
    } catch (e) {
      debugPrint("❌ Error removing bookmark: $e");
    }
  }

  /// Fetch all bookmarks for a book
  Future<List<Map<String, dynamic>>> fetchBookmarks(String userId, String bookId) async {
    try {
      final snapshot = await _database.ref('users/$userId/bookmarks/$bookId').get();
      if (snapshot.exists && snapshot.value is Map) {
        final data = snapshot.value as Map;
        List<Map<String, dynamic>> bookmarks = [];
        for (var entry in data.entries) {
          final val = Map<String, dynamic>.from(entry.value as Map);
          val['pageNumber'] = int.tryParse(entry.key.toString()) ?? 0;
          bookmarks.add(val);
        }
        bookmarks.sort((a, b) => (a['pageNumber'] as int).compareTo(b['pageNumber'] as int));
        return bookmarks;
      }
      return [];
    } catch (e) {
      debugPrint("❌ Error fetching bookmarks: $e");
      return [];
    }
  }
}
