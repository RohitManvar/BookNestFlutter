import 'package:booknest/core/format.dart';
import 'package:booknest/core/router.dart';
import 'package:booknest/models/book_text.dart';
import 'package:booknest/pages/discover_page.dart';
import 'package:booknest/providers/book_provider.dart';
import 'package:booknest/providers/library_provider.dart';
import 'package:booknest/providers/recommendation_provider.dart';
import 'package:flutter_test/flutter_test.dart';

Book book(String id, {String genre = 'Gothic', int words = 0, int? year}) =>
    Book(
      id: id,
      title: id,
      author: 'Author of $id',
      category: genre,
      coverUrl: '',
      words: words,
      year: year,
    );

void main() {
  group('readingStreak', () {
    final now = DateTime(2026, 3, 2, 9);
    test('counts back across a month boundary', () {
      final days = {'2026-03-02': 60, '2026-03-01': 5, '2026-02-28': 9};
      expect(readingStreak(days, now), 3);
    });
    test('survives until the end of a day with no reading yet', () {
      expect(readingStreak({'2026-03-01': 60, '2026-02-28': 60}, now), 2);
    });
    test('is broken by a missed day', () {
      expect(readingStreak({'2026-02-28': 60}, now), 0);
    });
  });

  test('bookmark positions round-trip', () {
    final b = Bookmark(position: Bookmark.encode(12, .25));
    expect(b.chapter, 12);
    expect(b.offset, closeTo(.25, .001));
    expect(Bookmark(position: Bookmark.encode(3, 1)).chapter, 3);
  });

  test('BookText maps chapter positions to the whole book', () {
    final text = BookText([
      const Chapter('One', ['aaaaa', 'bbbbb']),
      const Chapter('Two', ['cccccccccccccccccccccccccccccc']),
    ]);
    expect(text.fractionAt(0, 0), 0);
    expect(text.fractionAt(1, 0), .25);
    expect(text.fractionAt(1, 1), 1);
    expect(text.chapters[0].paragraphAt(.6), 'bbbbb');
    expect(text.chapters[0].paragraphAt(1), 'bbbbb');
  });

  group('searchBooks', () {
    final books = [
      book('Dracula', words: 900, year: 1897),
      book('Emma', genre: 'Romance', words: 500, year: 1815),
      book('Mystery box'),
    ];
    List<String> ids(List<Book> b) => [for (final x in b) x.id];

    test('matches every word, in any field', () {
      expect(ids(searchBooks(books, query: ' author EMMA ')), ['Emma']);
      expect(ids(searchBooks(books, query: 'romance')), ['Emma']);
      expect(searchBooks(books, query: 'emma dracula'), isEmpty);
    });
    test('filters by genre and sorts unknown values last', () {
      expect(ids(searchBooks(books, genre: 'Romance')), ['Emma']);
      expect(ids(searchBooks(books, sort: BookSort.shortest)), [
        'Emma', 'Dracula', 'Mystery box', //
      ]);
      expect(
        ids(searchBooks(books, sort: BookSort.oldest)).last,
        'Mystery box',
      );
    });
  });

  group('recommend', () {
    final books = [book('a'), book('b'), book('c', genre: 'Romance')];
    test('leads with the favourite genre and skips known books', () {
      final r = recommend(books, const UserDataState(library: ['a']));
      expect(r.reason, 'Because you like Gothic');
      expect([for (final b in r.books) b.id], ['b']);
    });
    test('never names a genre with nothing left to read', () {
      final r = recommend(books, const UserDataState(library: ['c']));
      expect(r.reason, 'Good places to start');
    });
  });

  group('resolveRedirect', () {
    String? go(
      String uri, {
      bool loading = false,
      bool signedIn = true,
      bool onboarded = true,
    }) => resolveRedirect(
      authLoading: loading,
      signedIn: signedIn,
      onboarded: onboarded,
      uri: Uri.parse(uri),
    );
    test('keeps a deep link while the session is restored', () {
      final splash = go('/book/walden', loading: true)!;
      expect(go(splash), '/book/walden');
    });
    test('sends signed-out readers to welcome', () {
      expect(go('/library', signedIn: false), Routes.welcome);
      expect(go('/login', signedIn: false), isNull);
    });
    test('shows onboarding once', () {
      expect(go('/welcome', onboarded: false), Routes.onboarding);
      expect(go('/start', onboarded: false), isNull);
      expect(go('/start'), Routes.home);
    });
    test('ignores links that leave the app or loop back', () {
      expect(go('/?from=https://evil.example'), Routes.home);
      expect(go('/?from=/login'), Routes.home);
    });
  });

  test('dates and durations read naturally', () {
    final now = DateTime(2026, 3, 1, 0, 30);
    expect(friendlyDate('2026-02-28T23:50:00', now), 'Yesterday');
    expect(friendlyDate('2025-12-31T10:00:00', now), '31 December 2025');
    expect(friendlyDate('nonsense', now), '');
    expect(duration(130), '2 h 10 min');
    expect(roughDuration(60), '1 hour');
  });
}
