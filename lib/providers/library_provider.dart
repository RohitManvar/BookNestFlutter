import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/user_repository.dart';
import '../repositories/auth_repository.dart';

class UserDataState {
  final List<String> favorites;
  final List<String> library;
  final bool isLoading;

  UserDataState({this.favorites = const [], this.library = const [], this.isLoading = true});

  UserDataState copyWith({List<String>? favorites, List<String>? library, bool? isLoading}) {
    return UserDataState(
      favorites: favorites ?? this.favorites,
      library: library ?? this.library,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class UserDataNotifier extends StateNotifier<UserDataState> {
  final UserRepository userRepository;
  final String? userId;

  UserDataNotifier(this.userRepository, this.userId) : super(UserDataState()) {
    if (userId != null) {
      _loadData();
    } else {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _loadData() async {
    if (userId == null) return;
    state = state.copyWith(isLoading: true);
    final favs = await userRepository.fetchFavorites(userId!);
    final lib = await userRepository.fetchLibrary(userId!);
    state = state.copyWith(favorites: favs, library: lib, isLoading: false);
  }

  Future<void> toggleFavorite(String bookId) async {
    if (userId == null) return;
    final isFav = state.favorites.contains(bookId);
    
    // Optimistic UI update
    List<String> newFavs = List.from(state.favorites);
    if (isFav) {
      newFavs.remove(bookId);
    } else {
      newFavs.add(bookId);
    }
    state = state.copyWith(favorites: newFavs);

    try {
      await userRepository.toggleFavorite(userId!, bookId, isFav);
    } catch (e) {
      // Revert on failure
      _loadData();
    }
  }

  Future<void> addToLibrary(String bookId, {bool purchased = false, double price = 0.0}) async {
    if (userId == null) return;
    
    // Optimistic UI
    List<String> newLib = List.from(state.library)..add(bookId);
    state = state.copyWith(library: newLib);

    try {
      await userRepository.addToLibrary(userId!, bookId, purchased: purchased, price: price);
    } catch (e) {
      // Revert
      _loadData();
    }
  }

  Future<void> removeFromLibrary(String bookId) async {
    if (userId == null) return;

    // Optimistic UI
    List<String> newLib = List.from(state.library)..remove(bookId);
    state = state.copyWith(library: newLib);

    try {
      await userRepository.removeFromLibrary(userId!, bookId);
    } catch (e) {
      _loadData();
    }
  }

  bool isFavorite(String bookId) => state.favorites.contains(bookId);
  bool isInLibrary(String bookId) => state.library.contains(bookId);
}

final userDataProvider = StateNotifierProvider<UserDataNotifier, UserDataState>((ref) {
  final userRepository = ref.watch(userRepositoryProvider);
  final authUser = ref.watch(authStateProvider).value;
  return UserDataNotifier(userRepository, authUser?.uid);
});
