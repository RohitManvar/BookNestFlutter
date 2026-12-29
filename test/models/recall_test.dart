import 'package:booknest/models/diary_entry.dart';
import 'package:booknest/models/recall.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final saved = DateTime(2026, 2, 27, 22);
  DiaryEntry entry(String id, {String? quote = 'q', DateTime? at}) =>
      DiaryEntry.empty('u').copyWith(
        id: id,
        quote: quote,
        createdAt: (at ?? saved).toIso8601String(),
      );

  test('a quote comes back two calendar days after it was saved', () {
    final e = entry('a');
    expect(e.recallReady(DateTime(2026, 2, 28, 23, 59)), isFalse);
    expect(e.recallReady(DateTime(2026, 3, 1)), isTrue);
  });

  test('remembering widens the gap until the quote is finished', () {
    var e = entry('a');
    final gaps = <int>[];
    var now = e.recallOn!;
    while (true) {
      e = e.remembered(now);
      final next = e.recallOn;
      if (next == null) break;
      gaps.add((next.difference(now).inHours / 24).round());
      now = next;
    }
    expect(gaps, [7, 21, 60, 180]);
    expect(e.recallReady(DateTime(2100)), isFalse);
  });

  test('forgetting starts again tomorrow', () {
    final now = DateTime(2026, 12, 31, 9);
    final e = entry('a').copyWith(recallStep: 3).forgotten(now);
    expect(e.recallStep, 0);
    expect(e.recallOn, DateTime(2027));
  });

  test('practising early does not change the schedule', () {
    final e = entry('a');
    expect(e.remembered(saved), e);
  });

  test('the queue holds ready quotes, oldest first, or all as practice', () {
    final list = [
      entry('new', at: DateTime(2026, 3, 9)),
      entry('later', at: DateTime(2026, 3, 2)),
      entry('old'),
      entry('note', quote: null),
      entry('blank', quote: '  '),
      entry('stopped').recallStopped(),
    ];
    List<String> ids(DateTime now) =>
        recallQueue(list, now).map((e) => e.id).toList();
    expect(ids(DateTime(2026, 3, 9)), ['old', 'later']);
    expect(ids(saved), ['old', 'later', 'new']);
  });
}
