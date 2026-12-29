import 'package:booknest/core/router.dart';
import 'package:booknest/main.dart';
import 'package:booknest/models/recall.dart';
import 'package:booknest/providers/diary_provider.dart';
import 'package:booknest/providers/library_provider.dart';
import 'package:booknest/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Drives the whole app on local storage. Any overflow or build error fails.
void main() {
  // The default test font is far wider than the real ones.
  setUpAll(() async {
    for (final (family, weights) in [
      ('Literata', ['400', '600', '700']),
      ('Figtree', ['400', '500', '600', '700']),
      ('AtkinsonHyperlegible', ['400', '700']),
    ]) {
      final loader = FontLoader(family);
      for (final w in weights) {
        loader.addFont(rootBundle.load('assets/fonts/$family-$w.ttf'));
      }
      await loader.load();
    }
  });

  Future<void> settle(WidgetTester tester) async {
    // Book text is decoded outside the fake clock.
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<ProviderContainer> launch(
    WidgetTester tester, {
    required Size size,
    Map<String, Object> stored = const {},
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    // Cached assets belong to the previous test's clock and never complete.
    rootBundle.clear();
    SharedPreferences.setMockInitialValues(stored);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: demoOverrides(prefs));
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BookNestApp(),
      ),
    );
    await settle(tester);
    return container;
  }

  const phone = Size(390, 844);
  const returning = {'demo_user_name': 'Ada', 'onboarding_complete': true};

  testWidgets('a new reader reaches a book, reads, bookmarks and returns', (
    tester,
  ) async {
    await launch(tester, size: phone);
    await tester.tap(find.text('Start reading'));
    await settle(tester);

    await tester.tap(find.text('Romance'));
    await tester.tap(find.text('Choose a book'));
    await settle(tester);
    expect(find.text('A good first read'), findsOneWidget);

    await tester.tap(find.text('See the book'));
    await settle(tester);
    await tester.tap(find.text('Start reading'));
    await settle(tester);
    expect(find.text('Chapter I'), findsOneWidget);

    await tester.tap(find.byTooltip('Bookmark this page'));
    await settle(tester);
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);

    await tester.tap(find.byTooltip('Next chapter'));
    await settle(tester);
    expect(find.text('Chapter II'), findsOneWidget);
    await tester.tap(find.byTooltip('Close book'));
    await settle(tester);
    expect(find.textContaining('Continue · '), findsOneWidget);
    // Lets the reader's own timers finish.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('pages turn by tap, key and swipe, and across chapters', (
    tester,
  ) async {
    final c = await launch(tester, size: phone, stored: returning);
    c
        .read(routerProvider)
        .go('${Routes.read('alice-in-wonderland')}?chapter=2');
    await settle(tester);
    expect(find.textContaining('1 of '), findsOneWidget);
    expect(find.textContaining('pages left in chapter'), findsOneWidget);

    await tester.tapAt(const Offset(370, 400));
    await settle(tester);
    expect(find.textContaining('2 of '), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(tester);
    expect(find.textContaining('3 of '), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(200, 0), 1000);
    await settle(tester);
    expect(find.textContaining('2 of '), findsOneWidget);
    await tester.tapAt(const Offset(20, 400));
    await settle(tester);

    // Back over the start of the chapter, then forward again.
    await tester.tapAt(const Offset(20, 400));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    final before = c.read(userDataProvider).progress['alice-in-wonderland']!;
    expect(before.page, 1);
    expect(before.offset, greaterThan(.5));
    await tester.tapAt(const Offset(370, 400));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    final after = c.read(userDataProvider).progress['alice-in-wonderland']!;
    expect((after.page, after.offset), (2, 0));
    await tester.pump(const Duration(seconds: 5));
  });

  Future<DiaryEntry> saveQuote(ProviderContainer c, {int daysAgo = 3}) async {
    final uid = c.read(authStateProvider).value!.uid;
    final now = DateTime.now();
    await c
        .read(diaryProvider.notifier)
        .save(
          DiaryEntry.empty(uid).copyWith(
            quote: 'Simplify, simplify.',
            body: 'Too many plans.',
            linkedBookId: 'walden',
            linkedBookTitle: 'Walden',
            createdAt: DateTime(
              now.year,
              now.month,
              now.day - daysAgo,
            ).toIso8601String(),
          ),
        );
    return (await c.read(diaryProvider.future)).single;
  }

  for (final (name, size, scale) in [
    ('small phone with large text', const Size(360, 640), 1.6),
    ('desktop', const Size(1280, 800), 1.0),
  ]) {
    testWidgets('a saved quote comes back on a $name', (tester) async {
      final c = await launch(
        tester,
        size: size,
        textScale: scale,
        stored: returning,
      );
      await saveQuote(c);
      await settle(tester);
      Future<void> tapText(String text) async {
        final target = find.text(text).hitTestable();
        if (target.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            find.text(text),
            150,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.ensureVisible(find.text(text));
          await tester.pump();
        }
        await tester.tap(find.text(text));
        await settle(tester);
      }

      await tapText('Look back');
      expect(find.text('Simplify, simplify.'), findsOneWidget);
      expect(find.text('Too many plans.'), findsNothing);
      await tapText('Reveal');
      expect(find.text('Too many plans.'), findsOneWidget);
      await tapText('I remembered');
      expect(find.text('All done'), findsOneWidget);
      await tapText('Done');
      expect(find.text('Look back'), findsNothing);

      final after = (await c.read(diaryProvider.future)).single;
      expect(after.recallStep, 1);
      expect(after.body, 'Too many plans.');
      c.read(routerProvider).go(Routes.journal);
      await settle(tester);
      expect(find.text('Your next quote comes back in 7 days'), findsOneWidget);
    });
  }

  testWidgets('a quote saved today can be practised or stopped', (
    tester,
  ) async {
    final c = await launch(tester, size: phone, stored: returning);
    await saveQuote(c, daysAgo: 0);
    await settle(tester);
    expect(find.text('Look back'), findsNothing);
    c.read(routerProvider).go(Routes.journal);
    await settle(tester);
    await tester.tap(find.text('Practise now'));
    await settle(tester);
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('Stop showing this quote'));
    await settle(tester);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.text('Practise now'), findsNothing);
    expect((await c.read(diaryProvider.future)).single.recalls, isFalse);
  });

  final screens = {
    Routes.home: 'Finish one this weekend',
    Routes.discover: '12 books',
    Routes.library: 'Nothing on the go',
    Routes.journal: 'Write an entry',
    Routes.journalNew: 'New entry',
    Routes.recall: 'No quotes to look back on',
    Routes.profile: 'Appearance',
    Routes.book('walden'): 'Henry David Thoreau',
    Routes.read('the-yellow-wallpaper'): 'The Yellow Wallpaper',
    Routes.book('missing'): 'Book not found',
    '/nowhere': 'Page not found',
  };
  for (final (name, size, scale) in [
    ('small phone with large text', const Size(360, 640), 1.6),
    ('desktop', const Size(1280, 800), 1.0),
  ]) {
    for (final MapEntry(key: path, value: text) in screens.entries) {
      testWidgets('$path fits a $name', (tester) async {
        final c = await launch(
          tester,
          size: size,
          textScale: scale,
          stored: returning,
        );
        c.read(routerProvider).go(path);
        await settle(tester);
        if (find.text(text).evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            find.text(text),
            200,
            scrollable: find.byType(Scrollable).first,
          );
        }
        expect(find.textContaining(text), findsWidgets);
        await tester.pump(const Duration(seconds: 5));
      });
    }
  }
}
