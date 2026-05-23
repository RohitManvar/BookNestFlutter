import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/user_repository.dart';
import '../repositories/auth_repository.dart';

class UserDataState {
  final List<String> favorites;
  final List<String> library;
  final bool isLoading;

  UserDataState({
    this.favorites = const [],
    this.library = const [],
    this.isLoading = true,
  });

  UserDataState copyWith({
    List<String>? favorites,
    List<String>? library,
    bool? isLoading,
  }) {
    return UserDataState(
      favorites: favorites ?? this.favorites,
      library: library ?? this.library,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class UserDataNotifier extends Notifier<UserDataState> {
  @override
  UserDataState build() {
    final authUser = ref.watch(authStateProvider).value;
    if (authUser != null) {
      _loadData(authUser.uid);
    }
    return UserDataState(isLoading: authUser != null);
  }

  UserRepository get _repo => ref.read(userRepositoryProvider);

  String? get _userId => ref.read(authStateProvider).value?.uid;

  Future<void> _loadData(String userId) async {
    final favs = await _repo.fetchFavorites(userId);
    final lib = await _repo.fetchLibrary(userId);
    if (ref.mounted) {
      state = state.copyWith(favorites: favs, library: lib, isLoading: false);
    }
  }

  Future<void> refresh() async {
    final uid = _userId;
    if (uid != null) await _loadData(uid);
  }

  Future<void> toggleFavorite(String bookId) async {
    final uid = _userId;
    if (uid == null) return;
    final isFav = state.favorites.contains(bookId);

    // Optimistic update
    final newFavs = List<String>.from(state.favorites);
    if (isFav) {
      newFavs.remove(bookId);
    } else {
      newFavs.add(bookId);
    }
    state = state.copyWith(favorites: newFavs);

    try {
      await _repo.toggleFavorite(uid, bookId, isFav);
    } catch (_) {
      await _loadData(uid);
    }
  }

  Future<void> addToLibrary(
    String bookId, {
    bool purchased = false,
    double price = 0.0,
  }) async {
    final uid = _userId;
    if (uid == null) return;

    // Optimistic update
    final newLib = List<String>.from(state.library)..add(bookId);
    state = state.copyWith(library: newLib);

    try {
      await _repo.addToLibrary(uid, bookId, purchased: purchased, price: price);
    } catch (_) {
      await _loadData(uid);
    }
  }

  Future<void> removeFromLibrary(String bookId) async {
    final uid = _userId;
    if (uid == null) return;

    // Optimistic update
    final newLib = List<String>.from(state.library)..remove(bookId);
    state = state.copyWith(library: newLib);

    try {
      await _repo.removeFromLibrary(uid, bookId);
    } catch (_) {
      await _loadData(uid);
    }
  }

  bool isFavorite(String bookId) => state.favorites.contains(bookId);
  bool isInLibrary(String bookId) => state.library.contains(bookId);
}

final userDataProvider = NotifierProvider<UserDataNotifier, UserDataState>(
  UserDataNotifier.new,
);
