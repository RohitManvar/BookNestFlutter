import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/auth_repository.dart';
import '../repositories/diary_repository.dart';

export '../repositories/diary_repository.dart';

/// All entries for the current user
final diaryEntriesProvider = FutureProvider<List<DiaryEntry>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return [];
  final repo = ref.read(diaryRepositoryProvider);
  return repo.fetchEntries(user.uid);
});

/// Single entry by id
final diaryEntryProvider =
    FutureProvider.family<DiaryEntry?, String>((ref, entryId) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return null;
  final repo = ref.read(diaryRepositoryProvider);
  return repo.fetchEntry(user.uid, entryId);
});

/// Notifier for create / update / delete — invalidates diaryEntriesProvider after each write
class DiaryNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<String> createEntry({
    required String title,
    required String body,
    required DiaryMood mood,
    String? linkedBookId,
    String? linkedBookTitle,
    int? linkedPageNumber,
    String? quote,
  }) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) throw Exception('Not authenticated');
    final repo = ref.read(diaryRepositoryProvider);
    final id = await repo.createEntry(
      userId: user.uid,
      title: title,
      body: body,
      mood: mood,
      linkedBookId: linkedBookId,
      linkedBookTitle: linkedBookTitle,
      linkedPageNumber: linkedPageNumber,
      quote: quote,
    );
    ref.invalidate(diaryEntriesProvider);
    return id;
  }

  Future<void> updateEntry(DiaryEntry entry) async {
    final repo = ref.read(diaryRepositoryProvider);
    await repo.updateEntry(entry);
    ref.invalidate(diaryEntriesProvider);
    ref.invalidate(diaryEntryProvider(entry.id));
  }

  Future<void> deleteEntry(String entryId) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) throw Exception('Not authenticated');
    final repo = ref.read(diaryRepositoryProvider);
    await repo.deleteEntry(user.uid, entryId);
    ref.invalidate(diaryEntriesProvider);
  }
}

final diaryNotifierProvider =
    AsyncNotifierProvider<DiaryNotifier, void>(DiaryNotifier.new);
