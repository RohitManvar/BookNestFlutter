import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_database.dart';
import '../models/reading.dart';

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(databaseProvider)),
);

/// Everything stored under `users/{uid}`. Reads throw when they fail, so the
/// UI can tell "nothing saved yet" apart from "could not load".
class UserRepository {
  UserRepository(this._db);
  final AppDatabase _db;

  String _now() => DateTime.now().toIso8601String();

  /// Ids under a shelf node, oldest first.
  Future<List<String>> _ids(String path, String dateField) async {
    final data = await _db.getMap(path);
    String date(String id) {
      final v = data[id];
      return v is Map ? v[dateField]?.toString() ?? '' : '';
    }

    return data.keys.toList()..sort((a, b) => date(a).compareTo(date(b)));
  }

  Future<List<String>> fetchFavorites(String userId) =>
      _ids('users/$userId/favorites', 'addedAt');

  Future<List<String>> fetchLibrary(String userId) =>
      _ids('users/$userId/library', 'addedAt');

  Future<List<String>> fetchCompletedBooks(String userId) =>
      _ids('users/$userId/completed', 'completedAt');

  /// Returns whether the book is a favourite afterwards.
  Future<bool> toggleFavorite(
    String userId,
    String bookId,
    bool isCurrentlyFavorite,
  ) async {
    final path = 'users/$userId/favorites/$bookId';
    if (isCurrentlyFavorite) {
      await _db.remove(path);
    } else {
      await _db.set(path, {'bookId': bookId, 'addedAt': _now()});
    }
    return !isCurrentlyFavorite;
  }

  Future<void> addToLibrary(
    String userId,
    String bookId, {
    bool purchased = false,
    double price = 0.0,
  }) => _db.set('users/$userId/library/$bookId', {
    'bookId': bookId,
    'addedAt': _now(),
    'purchased': purchased,
    if (purchased) 'purchaseDate': _now(),
    if (purchased) 'price': price,
  });

  Future<void> removeFromLibrary(String userId, String bookId) =>
      _db.remove('users/$userId/library/$bookId');

  Future<void> setCompleted(String userId, String bookId, bool completed) {
    final path = 'users/$userId/completed/$bookId';
    return completed
        ? _db.set(path, {'bookId': bookId, 'completedAt': _now()})
        : _db.remove(path);
  }

  Future<void> saveProgress(
    String userId,
    String bookId,
    ReadingProgress progress,
  ) => _db.set('users/$userId/progress/$bookId', progress.toMap());

  Future<Map<String, ReadingProgress>> fetchAllProgress(String userId) async {
    final data = await _db.getMap('users/$userId/progress');
    return {
      for (final e in data.entries)
        if (e.value is Map) e.key: ReadingProgress.fromMap(e.value as Map),
    };
  }

  /// Seconds read per day, keyed by [dayKey].
  Future<Map<String, int>> fetchReadingTime(String userId) async {
    final data = await _db.getMap('users/$userId/readingTime');
    return {
      for (final e in data.entries)
        if (e.value is num) e.key: (e.value as num).toInt(),
    };
  }

  Future<void> saveReadingTime(String userId, String day, int seconds) =>
      _db.set('users/$userId/readingTime/$day', seconds);

  Future<void> addBookmark(
    String userId,
    String bookId,
    int position,
    String? note,
  ) => _db.set('users/$userId/bookmarks/$bookId/$position', {
    'pageNumber': position,
    'note': note ?? '',
    'createdAt': _now(),
  });

  Future<void> removeBookmark(String userId, String bookId, int position) =>
      _db.remove('users/$userId/bookmarks/$bookId/$position');

  /// In reading order.
  Future<List<Bookmark>> fetchBookmarks(String userId, String bookId) async {
    final data = await _db.getMap('users/$userId/bookmarks/$bookId');
    return [
      for (final e in data.entries)
        if (e.value is Map && int.tryParse(e.key) != null)
          Bookmark(
            position: int.parse(e.key),
            note: (e.value as Map)['note']?.toString() ?? '',
          ),
    ]..sort((a, b) => a.position.compareTo(b.position));
  }

  Future<void> saveGenres(String userId, List<String> genres) =>
      _db.set('users/$userId/preferences/genres', genres);

  Future<List<String>> fetchGenres(String userId) async {
    final data = await _db.getMap('users/$userId/preferences/genres');
    return data.values.map((v) => v.toString()).toList();
  }

  /// Removes everything the reader stored, including their public reviews.
  /// Called just before the account is deleted.
  Future<void> deleteAllData(String userId) async {
    final reviewed = await _db.getMap('users/$userId/reviewed');
    for (final bookId in reviewed.keys) {
      await _db.remove('reviews/$bookId/$userId');
    }
    await _db.remove('users/$userId');
    await _db.remove('diary/$userId');
  }
}
