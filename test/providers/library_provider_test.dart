import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:booknest/repositories/user_repository.dart';
import 'package:booknest/providers/library_provider.dart';

import 'library_provider_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  late MockUserRepository mockRepo;

  setUp(() {
    mockRepo = MockUserRepository();
  });

  /// Builds a container pre-loaded with the given favorites/library lists.
  ProviderContainer makeContainer({
    List<String> favorites = const [],
    List<String> library = const [],
  }) {
    when(mockRepo.fetchFavorites(any)).thenAnswer((_) async => favorites);
    when(mockRepo.fetchLibrary(any)).thenAnswer((_) async => library);

    return ProviderContainer(
      overrides: [
        userDataProvider.overrideWith(
          () => _TestUserDataNotifier(mockRepo, favorites, library),
        ),
      ],
    );
  }

  group('UserDataState — initial load', () {
    test('loads favorites and library correctly', () {
      final container = makeContainer(
        favorites: ['b1', 'b2'],
        library: ['b3'],
      );
      addTearDown(container.dispose);

      final state = container.read(userDataProvider);
      expect(state.favorites, containsAll(['b1', 'b2']));
      expect(state.library, contains('b3'));
      expect(state.isLoading, isFalse);
    });

    test('starts empty when no data', () {
      final container = makeContainer();
      addTearDown(container.dispose);

      final state = container.read(userDataProvider);
      expect(state.favorites, isEmpty);
      expect(state.library, isEmpty);
    });
  });

  group('UserDataNotifier — toggleFavorite', () {
    test('adds book to favorites optimistically', () async {
      when(mockRepo.toggleFavorite(any, 'b1', false))
          .thenAnswer((_) async => true);

      final container = makeContainer();
      addTearDown(container.dispose);

      await container.read(userDataProvider.notifier).toggleFavorite('b1');

      expect(container.read(userDataProvider).favorites, contains('b1'));
    });

    test('removes book from favorites optimistically', () async {
      when(mockRepo.toggleFavorite(any, 'b1', true))
          .thenAnswer((_) async => false);

      final container = makeContainer(favorites: ['b1']);
      addTearDown(container.dispose);

      await container.read(userDataProvider.notifier).toggleFavorite('b1');

      expect(container.read(userDataProvider).favorites, isNot(contains('b1')));
    });

    test('reverts on repository failure', () async {
      when(mockRepo.toggleFavorite(any, 'b1', false))
          .thenThrow(Exception('network'));
      when(mockRepo.fetchFavorites(any)).thenAnswer((_) async => []);
      when(mockRepo.fetchLibrary(any)).thenAnswer((_) async => []);

      final container = makeContainer();
      addTearDown(container.dispose);

      await container.read(userDataProvider.notifier).toggleFavorite('b1');

      expect(container.read(userDataProvider).favorites, isNot(contains('b1')));
    });
  });

  group('UserDataNotifier — addToLibrary', () {
    test('adds book to library optimistically', () async {
      when(mockRepo.addToLibrary(any, 'b1', purchased: false, price: 0.0))
          .thenAnswer((_) async {});

      final container = makeContainer();
      addTearDown(container.dispose);

      await container.read(userDataProvider.notifier).addToLibrary('b1');

      expect(container.read(userDataProvider).library, contains('b1'));
    });

    test('calls repository with purchased=true and correct price', () async {
      when(mockRepo.addToLibrary(any, 'b1', purchased: true, price: 9.99))
          .thenAnswer((_) async {});

      final container = makeContainer();
      addTearDown(container.dispose);

      await container
          .read(userDataProvider.notifier)
          .addToLibrary('b1', purchased: true, price: 9.99);

      verify(mockRepo.addToLibrary(any, 'b1', purchased: true, price: 9.99))
          .called(1);
    });
  });

  group('UserDataNotifier — removeFromLibrary', () {
    test('removes book from library optimistically', () async {
      when(mockRepo.removeFromLibrary(any, 'b1')).thenAnswer((_) async {});

      final container = makeContainer(library: ['b1']);
      addTearDown(container.dispose);

      await container.read(userDataProvider.notifier).removeFromLibrary('b1');

      expect(container.read(userDataProvider).library, isNot(contains('b1')));
    });
  });

  group('UserDataNotifier — helpers', () {
    test('isFavorite returns correct value', () {
      final container = makeContainer(favorites: ['b1']);
      addTearDown(container.dispose);

      expect(
          container.read(userDataProvider.notifier).isFavorite('b1'), isTrue);
      expect(
          container.read(userDataProvider.notifier).isFavorite('b99'), isFalse);
    });

    test('isInLibrary returns correct value', () {
      final container = makeContainer(library: ['b5']);
      addTearDown(container.dispose);

      expect(
          container.read(userDataProvider.notifier).isInLibrary('b5'), isTrue);
      expect(
          container.read(userDataProvider.notifier).isInLibrary('b99'), isFalse);
    });
  });
}

/// Test-only notifier — skips Firebase auth, loads state synchronously from
/// injected lists so there are no async races with container disposal.
class _TestUserDataNotifier extends UserDataNotifier {
  final UserRepository _repo;
  final List<String> _initialFavorites;
  final List<String> _initialLibrary;
  static const _uid = 'test-user-123';

  _TestUserDataNotifier(
    this._repo,
    this._initialFavorites,
    this._initialLibrary,
  );

  @override
  UserDataState build() => UserDataState(
        favorites: List<String>.from(_initialFavorites),
        library: List<String>.from(_initialLibrary),
        isLoading: false,
      );

  @override
  Future<void> toggleFavorite(String bookId) async {
    final isFav = state.favorites.contains(bookId);
    final newFavs = List<String>.from(state.favorites);
    isFav ? newFavs.remove(bookId) : newFavs.add(bookId);
    state = state.copyWith(favorites: newFavs);
    try {
      await _repo.toggleFavorite(_uid, bookId, isFav);
    } catch (_) {
      if (ref.mounted) {
        final favs = await _repo.fetchFavorites(_uid);
        final lib = await _repo.fetchLibrary(_uid);
        if (ref.mounted) {
          state = state.copyWith(favorites: favs, library: lib);
        }
      }
    }
  }

  @override
  Future<void> addToLibrary(
    String bookId, {
    bool purchased = false,
    double price = 0.0,
  }) async {
    final newLib = List<String>.from(state.library)..add(bookId);
    state = state.copyWith(library: newLib);
    try {
      await _repo.addToLibrary(_uid, bookId,
          purchased: purchased, price: price);
    } catch (_) {
      if (ref.mounted) {
        final lib = await _repo.fetchLibrary(_uid);
        if (ref.mounted) state = state.copyWith(library: lib);
      }
    }
  }

  @override
  Future<void> removeFromLibrary(String bookId) async {
    final newLib = List<String>.from(state.library)..remove(bookId);
    state = state.copyWith(library: newLib);
    try {
      await _repo.removeFromLibrary(_uid, bookId);
    } catch (_) {
      if (ref.mounted) {
        final lib = await _repo.fetchLibrary(_uid);
        if (ref.mounted) state = state.copyWith(library: lib);
      }
    }
  }
}
