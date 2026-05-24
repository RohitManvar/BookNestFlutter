import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/diary_entry.dart';

export '../models/diary_entry.dart';

final diaryRepositoryProvider = Provider<DiaryRepository>((ref) {
  return DiaryRepository();
});

class DiaryRepository {
  final _db = FirebaseDatabase.instance;

  DatabaseReference _userRef(String userId) =>
      _db.ref('diary/$userId');

  Future<String> createEntry({
    required String userId,
    required String title,
    required String body,
    required DiaryMood mood,
    String? linkedBookId,
    String? linkedBookTitle,
    int? linkedPageNumber,
    String? quote,
  }) async {
    try {
      final ref = _userRef(userId).push();
      final now = DateTime.now().toIso8601String();
      await ref.set({
        'userId': userId,
        'title': title,
        'body': body,
        'mood': mood.name,
        'createdAt': now,
        'updatedAt': now,
        if (linkedBookId != null) 'linkedBookId': linkedBookId,
        if (linkedBookTitle != null) 'linkedBookTitle': linkedBookTitle,
        if (linkedPageNumber != null) 'linkedPageNumber': linkedPageNumber,
        if (quote != null) 'quote': quote,
      });
      return ref.key!;
    } catch (e) {
      debugPrint('❌ Error creating diary entry: $e');
      throw Exception('Failed to create diary entry: $e');
    }
  }

  Future<void> updateEntry(DiaryEntry entry) async {
    try {
      await _userRef(entry.userId).child(entry.id).update({
        'title': entry.title,
        'body': entry.body,
        'mood': entry.mood.name,
        'updatedAt': DateTime.now().toIso8601String(),
        'linkedBookId': entry.linkedBookId,
        'linkedBookTitle': entry.linkedBookTitle,
        'linkedPageNumber': entry.linkedPageNumber,
        'quote': entry.quote,
      });
    } catch (e) {
      debugPrint('❌ Error updating diary entry: $e');
      throw Exception('Failed to update diary entry: $e');
    }
  }

  Future<void> deleteEntry(String userId, String entryId) async {
    try {
      await _userRef(userId).child(entryId).remove();
    } catch (e) {
      debugPrint('❌ Error deleting diary entry: $e');
      throw Exception('Failed to delete diary entry: $e');
    }
  }

  Future<List<DiaryEntry>> fetchEntries(String userId) async {
    try {
      final snapshot = await _userRef(userId).get();
      if (snapshot.exists && snapshot.value is Map) {
        final map = snapshot.value as Map;
        return map.entries
            .map((e) => DiaryEntry.fromMap(e.key, Map.from(e.value as Map)))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
      return [];
    } catch (e) {
      debugPrint('❌ Error fetching diary entries: $e');
      return [];
    }
  }

  Future<DiaryEntry?> fetchEntry(String userId, String entryId) async {
    try {
      final snapshot = await _userRef(userId).child(entryId).get();
      if (snapshot.exists && snapshot.value is Map) {
        return DiaryEntry.fromMap(entryId, Map.from(snapshot.value as Map));
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error fetching diary entry: $e');
      return null;
    }
  }
}
