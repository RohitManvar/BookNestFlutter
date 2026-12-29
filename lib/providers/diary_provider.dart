import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/auth_repository.dart';
import '../repositories/diary_repository.dart';

export '../repositories/diary_repository.dart';

/// The signed-in reader's journal, newest first.
class DiaryNotifier extends AsyncNotifier<List<DiaryEntry>> {
  DiaryRepository get _repo => ref.read(diaryRepositoryProvider);

  @override
  Future<List<DiaryEntry>> build() async {
    final uid = ref.watch(authStateProvider.select((s) => s.value?.uid));
    if (uid == null) return [];
    return ref.watch(diaryRepositoryProvider).fetchEntries(uid);
  }

  Future<void> save(DiaryEntry entry) async {
    await _repo.save(entry);
    ref.invalidateSelf();
  }

  Future<void> saveRecall(DiaryEntry entry) async {
    await _repo.saveRecall(entry);
    ref.invalidateSelf();
  }

  Future<void> delete(DiaryEntry entry) async {
    await _repo.delete(entry.userId, entry.id);
    ref.invalidateSelf();
  }
}

final diaryProvider = AsyncNotifierProvider<DiaryNotifier, List<DiaryEntry>>(
  DiaryNotifier.new,
);
