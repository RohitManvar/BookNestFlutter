import 'diary_entry.dart';

/// Brings saved quotes back at growing intervals, so they are remembered.
extension Recall on DiaryEntry {
  /// Days between one look at a quote and the next.
  static const steps = [2, 7, 21, 60, 180];

  /// Whether the quote is still coming back.
  bool get recalls =>
      (quote ?? '').trim().isNotEmpty && recallStep < steps.length;

  /// The day the quote next comes back. New quotes start from the day they
  /// were saved.
  DateTime? get recallOn {
    if (!recalls) return null;
    final due = DateTime.tryParse(recallDue ?? '');
    if (due != null) return due;
    final saved = DateTime.tryParse(createdAt)?.toLocal();
    return saved == null ? null : _daysAfter(saved, steps.first);
  }

  bool recallReady(DateTime now) {
    final on = recallOn;
    return on != null && !on.isAfter(now);
  }

  /// Moves the quote on to the next, longer interval. Looking at one before
  /// its day is practice and leaves the schedule alone.
  DiaryEntry remembered(DateTime now) {
    if (!recallReady(now)) return this;
    final next = recallStep + 1;
    return copyWith(
      recallStep: next,
      recallDue: next < steps.length ? _day(now, steps[next]) : null,
    );
  }

  /// Starts again from tomorrow.
  DiaryEntry forgotten(DateTime now) =>
      copyWith(recallStep: 0, recallDue: _day(now, 1));

  DiaryEntry recallStopped() =>
      copyWith(recallStep: steps.length, recallDue: null);
}

DateTime _daysAfter(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

String _day(DateTime now, int days) =>
    _daysAfter(now, days).toIso8601String().substring(0, 10);

/// The quotes to look back on, longest waiting first. When none are ready,
/// every quote still coming back is offered as practice.
List<DiaryEntry> recallQueue(List<DiaryEntry> entries, DateTime now) {
  final active = entries.where((e) => e.recallOn != null).toList()
    ..sort((a, b) => a.recallOn!.compareTo(b.recallOn!));
  final ready = active.where((e) => e.recallReady(now)).toList();
  return ready.isEmpty ? active : ready;
}
