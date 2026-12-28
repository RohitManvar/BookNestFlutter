import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_database.dart';
import '../models/diary_entry.dart';

export '../models/diary_entry.dart';

final diaryRepositoryProvider = Provider<DiaryRepository>(
  (ref) => DiaryRepository(ref.watch(databaseProvider)),
);

class DiaryRepository {
  DiaryRepository(this._db);
  final AppDatabase _db;

  /// Creates the entry when its id is empty, otherwise updates it.
  /// Returns the entry id.
  Future<String> save(DiaryEntry entry) async {
    final path = 'diary/${entry.userId}';
    final id = entry.id.isEmpty ? _db.newKey(path) : entry.id;
    await _db.update('$path/$id', {
      'userId': entry.userId,
      'title': entry.title,
      'body': entry.body,
      'mood': entry.mood.name,
      'createdAt': entry.createdAt,
      'updatedAt': DateTime.now().toIso8601String(),
      'linkedBookId': entry.linkedBookId,
      'linkedBookTitle': entry.linkedBookTitle,
      'linkedPageNumber': entry.linkedPageNumber,
      'quote': entry.quote,
    });
    return id;
  }

  /// Saves only when the quote comes back, leaving what was written alone.
  Future<void> saveRecall(DiaryEntry entry) => _db.update(
    'diary/${entry.userId}/${entry.id}',
    {'recallStep': entry.recallStep, 'recallDue': entry.recallDue},
  );

  Future<void> delete(String userId, String entryId) =>
      _db.remove('diary/$userId/$entryId');

  /// Newest first.
  Future<List<DiaryEntry>> fetchEntries(String userId) async {
    final data = await _db.getMap('diary/$userId');
    return [
      for (final e in data.entries)
        if (e.value is Map) DiaryEntry.fromMap(e.key, e.value as Map),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
