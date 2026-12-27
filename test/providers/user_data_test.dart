import 'package:booknest/core/app_database.dart';
import 'package:booknest/main.dart';
import 'package:booknest/providers/diary_provider.dart';
import 'package:booknest/providers/library_provider.dart';
import 'package:booknest/repositories/auth_repository.dart';
import 'package:booknest/repositories/review_repository.dart';
import 'package:booknest/repositories/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local storage whose reads and writes can be made to fail.
class FlakyDatabase extends LocalDatabase {
  FlakyDatabase(super.prefs);
  bool offline = false;

  @override
  Future<Object?> get(String path) =>
      offline ? Future.error('offline') : super.get(path);
  @override
  Future<void> set(String path, Object? value) =>
      offline ? Future.error('offline') : super.set(path, value);
}

void main() {
  late SharedPreferences prefs;
  late FlakyDatabase db;
  late ProviderContainer container;

  Future<void> start() async {
    db = FlakyDatabase(prefs);
    container = ProviderContainer(
      overrides: [
        ...demoOverrides(prefs),
        userRepositoryProvider.overrideWith((ref) => UserRepository(db)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(userDataProvider, (_, _) {});
    await container.read(authStateProvider.future);
    await pumpEventQueue();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({'demo_user_name': 'Ada'});
    prefs = await SharedPreferences.getInstance();
    await start();
  });

  UserDataState state() => container.read(userDataProvider);
  UserDataNotifier notifier() => container.read(userDataProvider.notifier);

  test('shelves, progress and reading time survive a restart', () async {
    await notifier().toggleFavorite('walden');
    await notifier().addToLibrary('emma');
    await notifier().setCompleted('emma', true);
    await notifier().saveProgress(
      'emma',
      const ReadingProgress(page: 3, fraction: .5, offset: .25),
    );
    await notifier().addReadingTime(const Duration(seconds: 90));
    await notifier().addReadingTime(const Duration(seconds: 45));

    await start();
    expect(state().isLoading, isFalse);
    expect(state().favorites, ['walden']);
    expect(state().completed, ['emma']);
    expect(state().reading, isEmpty);
    expect(state().progress['emma']!.offset, .25);
    expect(state().minutesOn(DateTime.now()), 2);
    expect(state().streak, 1);
  });

  test('a change that cannot be saved is rolled back and reported', () async {
    await notifier().toggleFavorite('walden');
    db.offline = true;
    expect(await notifier().toggleFavorite('walden'), isFalse);
    expect(state().favorites, ['walden']);
    expect(await notifier().addToLibrary('emma'), isFalse);
    expect(state().library, isEmpty);
  });

  test('a failed load is not mistaken for an empty library', () async {
    db.offline = true;
    container.invalidate(userDataProvider);
    await pumpEventQueue();
    expect(state().failed, isTrue);
    expect(state().isLoading, isFalse);
  });

  test('re-reading a book keeps its original place on the shelf', () async {
    await notifier().addToLibrary('a');
    await notifier().addToLibrary('b');
    await notifier().addToLibrary('a');
    expect(state().library, ['a', 'b']);
  });

  test('changing the display name does not reload the shelves', () async {
    await notifier().addToLibrary('a');
    db.offline = true; // Any reload would now fail.
    await container.read(authRepositoryProvider).updateName('Grace');
    await pumpEventQueue();
    expect(container.read(authStateProvider).value!.name, 'Grace');
    expect(state().library, ['a']);
    expect(state().failed, isFalse);
  });

  test('deleting an account removes private data and public reviews', () async {
    final local = LocalDatabase(prefs);
    final reviews = ReviewRepository(local);
    final diary = DiaryRepository(local);
    for (final id in ['u1', 'u2']) {
      await reviews.submitReview(
        bookId: 'emma',
        userId: id,
        userName: id,
        rating: 4,
        text: 'Good', //
      );
      await diary.save(DiaryEntry.empty(id).copyWith(body: 'Private'));
    }
    await UserRepository(local).deleteAllData('u1');

    expect((await reviews.fetchReviews('emma')).single.userId, 'u2');
    expect(await diary.fetchEntries('u1'), isEmpty);
    expect(await diary.fetchEntries('u2'), hasLength(1));
  });

  test('clearing an entry’s quote and book removes them', () async {
    final diary = DiaryRepository(LocalDatabase(prefs));
    await diary.save(
      DiaryEntry.empty('u').copyWith(body: 'x', quote: 'q', linkedBookId: 'b'),
    );
    final saved = (await diary.fetchEntries('u')).single;
    expect(saved.quote, 'q');
    await diary.save(saved.copyWith(quote: null, linkedBookId: null));
    final edited = (await diary.fetchEntries('u')).single;
    expect(edited.id, saved.id);
    expect(edited.quote, isNull);
    expect(edited.linkedBookId, isNull);
  });
}
