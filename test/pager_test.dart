import 'dart:convert';
import 'dart:io';

import 'package:booknest/app_theme.dart';
import 'package:booknest/models/book_text.dart';
import 'package:booknest/widgets/pager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    final loader = FontLoader('Literata')
      ..addFont(rootBundle.load('assets/fonts/Literata-400.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Literata-600.ttf'));
    await loader.load();
  });

  BookText load(String name) => BookText.fromJson(
    jsonDecode(File('assets/books/$name.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  PageLayout layout({
    double width = 342,
    double height = 700,
    double size = 19,
    double scale = 1,
    int columns = 1,
  }) => PageLayout(
    width: width,
    height: height,
    columns: columns,
    body: TextStyle(fontFamily: 'Literata', fontSize: size, height: 1.6),
    title: TextStyle(
      fontFamily: 'Literata',
      fontSize: size * 1.6,
      height: 1.2,
      fontWeight: FontWeight.w600,
    ),
    scaler: TextScaler.linear(scale),
  );
  String squash(String s) => s.replaceAll(RegExp(r'\s+'), '');

  for (final (name, l) in [
    ('phone', layout()),
    ('large text', layout(width: 312, height: 520, size: 32, scale: 1.6)),
    ('two columns', layout(width: 480, columns: 2)),
  ]) {
    test('no text is lost between pages: $name', () {
      for (final book in ['alice', 'jekyll']) {
        final text = load(book);
        final pager = Pager(text, l);
        for (final (i, c) in text.chapters.indexed) {
          final pages = pager.pages(i);
          expect(
            squash(pages.expand((p) => p.pieces).map((p) => p.text).join()),
            squash(c.title + c.paragraphs.join()),
          );
          expect(pages.first.start, 0);
          expect(pages.last.end, c.length);
          for (var v = 0; v < pager.views(i); v++) {
            final at = pager.positionOf(i, v);
            // Only a title spread over several pages shares its position.
            if (v == 0 || at > 0) expect(pager.viewAt(i, at), v);
          }
        }
      }
    });

    testWidgets('every page fits: $name', (tester) async {
      tester.view.physicalSize = Size(
        l.width * l.columns + columnGap * (l.columns - 1) + 20,
        l.height + 120,
      );
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final text = load('alice');
      final pager = Pager(text, l);
      for (var v = 0; v < pager.views(0); v++) {
        if (v > 0 && pager.positionOf(0, v) == 0) continue;
        // An overflow fails the test.
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: PagedChapter(
              key: ValueKey(v),
              pager: pager,
              chapter: 0,
              position: pager.positionOf(0, v),
              padding: const EdgeInsets.symmetric(vertical: 60),
              onMoved: (_) {},
              onChapter: (_, _) {},
              onSelected: (_) {},
              end: const SizedBox(),
            ),
          ),
        );
        expect(find.text('${v + 1} of ${pager.views(0)}'), findsOneWidget);
      }
    });
  }

  test('the longest chapter is split quickly enough to open', () {
    final text = load('walden');
    final watch = Stopwatch()..start();
    Pager(text, layout()).pages(0);
    debugPrint('Longest chapter: ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsedMilliseconds, lessThan(2000));
  });
}
