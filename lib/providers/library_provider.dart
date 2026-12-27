import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/reading.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';

export '../models/reading.dart';

class UserDataState {
  const UserDataState({
    this.favorites = const [],
    this.library = const [],
    this.completed = const [],
    this.progress = const {},
    this.readingTime = const {},
    this.genres = const [],
    this.isLoading = true,
    this.failed = false,
  });

  /// Book ids, oldest first.
  final List<String> favorites;
  final List<String> library;
  final List<String> completed;

  final Map<String, ReadingProgress> progress;

  /// Seconds read per day, keyed by [dayKey].
  final Map<String, int> readingTime;
  final List<String> genres;
  final bool isLoading;

  /// The last load failed, so the lists above may be out of date.
  final bool failed;

  int minutesOn(DateTime day) => (readingTime[dayKey(day)] ?? 0) ~/ 60;
  int get streak => readingStreak(readingTime, DateTime.now());

  /// Unfinished books, most recently read first.
  List<String> get reading {
    String at(String id) => progress[id]?.updatedAt ?? '';
    return library.where((id) => !completed.contains(id)).toList()
      ..sort((a, b) => at(b).compareTo(at(a)));
  }

  UserDataState copyWith({
    List<String>? favorites,
    List<String>? library,
    List<String>? completed,
    Map<String, ReadingProgress>? progress,
    Map<String, int>? readingTime,
    List<String>? genres,
    bool? isLoading,
    bool? failed,
  }) => UserDataState(
    favorites: favorites ?? this.favorites,
    library: library ?? this.library,
    completed: completed ?? this.completed,
    progress: progress ?? this.progress,
    readingTime: readingTime ?? this.readingTime,
    genres: genres ?? this.genres,
    isLoading: isLoading ?? this.isLoading,
    failed: failed ?? this.failed,
  );
}

/// Shelves, progress and reading time for the signed-in reader. Changes show
/// immediately, then are saved. Each action returns false if saving failed, in
/// which case the change has been rolled back.
class UserDataNotifier extends Notifier<UserDataState> {
  @override
  UserDataState build() {
    // Only the uid matters: renaming the account must not reload everything.
    final uid = ref.watch(authStateProvider.select((s) => s.value?.uid));
    ref.watch(userRepositoryProvider);
    if (uid == null) return const UserDataState(isLoading: false);
    Future.microtask(() => _load(uid));
    return const UserDataState();
  }

  UserRepository get _repo => ref.read(userRepositoryProvider);

  /// Null when signed out, or when a reader closes after the app has gone.
  String? get _uid =>
      ref.mounted ? ref.read(authStateProvider).value?.uid : null;

  Future<void> _load(String uid) async {
    try {
      final (favorites, library, completed, progress, time, genres) = await (
        _repo.fetchFavorites(uid),
        _repo.fetchLibrary(uid),
        _repo.fetchCompletedBooks(uid),
        _repo.fetchAllProgress(uid),
        _repo.fetchReadingTime(uid),
        _repo.fetchGenres(uid),
      ).wait;
      if (!ref.mounted || _uid != uid) return;
      state = UserDataState(
        favorites: favorites,
        library: library,
        completed: completed,
        progress: progress,
        readingTime: time,
        genres: genres,
        isLoading: false,
      );
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isLoading: false, failed: true);
    }
  }

  Future<void> refresh() async {
    final uid = _uid;
    if (uid != null) await _load(uid);
  }

  Future<bool> _apply(
    UserDataState next,
    Future<void> Function(String uid) save,
  ) async {
    final uid = _uid;
    if (uid == null) return false;
    final previous = state;
    state = next;
    try {
      await save(uid);
      return true;
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(
          favorites: previous.favorites,
          library: previous.library,
          completed: previous.completed,
          genres: previous.genres,
        );
      }
      return false;
    }
  }

  static List<String> _with(List<String> ids, String id) => [
    ...ids.where((i) => i != id),
    id,
  ];
  static List<String> _without(List<String> ids, String id) =>
      ids.where((i) => i != id).toList();

  Future<bool> toggleFavorite(String bookId) {
    final saved = state.favorites.contains(bookId);
    return _apply(
      state.copyWith(
        favorites: (saved ? _without : _with)(state.favorites, bookId),
      ),
      (uid) => _repo.toggleFavorite(uid, bookId, saved),
    );
  }

  Future<bool> addToLibrary(
    String bookId, {
    bool purchased = false,
    double price = 0.0,
  }) {
    if (state.library.contains(bookId) && !purchased) return Future.value(true);
    return _apply(
      state.copyWith(library: _with(state.library, bookId)),
      (uid) =>
          _repo.addToLibrary(uid, bookId, purchased: purchased, price: price),
    );
  }

  Future<bool> removeFromLibrary(String bookId) => _apply(
    state.copyWith(library: _without(state.library, bookId)),
    (uid) => _repo.removeFromLibrary(uid, bookId),
  );

  Future<bool> setCompleted(String bookId, bool completed) => _apply(
    state.copyWith(
      completed: (completed ? _with : _without)(state.completed, bookId),
    ),
    (uid) => _repo.setCompleted(uid, bookId, completed),
  );

  Future<bool> setGenres(List<String> genres) => _apply(
    state.copyWith(genres: genres),
    (uid) => _repo.saveGenres(uid, genres),
  );

  /// Best effort: a failed save is retried by the next position change.
  Future<void> saveProgress(String bookId, ReadingProgress progress) async {
    final uid = _uid;
    if (uid == null) return;
    state = state.copyWith(progress: {...state.progress, bookId: progress});
    try {
      await _repo.saveProgress(uid, bookId, progress);
    } catch (_) {}
  }

  Future<void> addReadingTime(Duration time) async {
    final uid = _uid;
    if (uid == null || time.inSeconds == 0) return;
    final day = dayKey(DateTime.now());
    final total = (state.readingTime[day] ?? 0) + time.inSeconds;
    state = state.copyWith(readingTime: {...state.readingTime, day: total});
    try {
      await _repo.saveReadingTime(uid, day, total);
    } catch (_) {}
  }
}

final userDataProvider = NotifierProvider<UserDataNotifier, UserDataState>(
  UserDataNotifier.new,
);
