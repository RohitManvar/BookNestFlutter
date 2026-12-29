/// Where a reader is in a book.
class ReadingProgress {
  const ReadingProgress({
    required this.page,
    this.fraction = 0,
    this.offset = 0,
    this.updatedAt = '',
  });

  /// PDF page number, or chapter number for reflowable text. Starts at 1.
  final int page;

  /// How much of the whole book has been read, 0 to 1.
  final double fraction;

  /// Position within the chapter, 0 to 1. Unused for PDFs.
  final double offset;
  final String updatedAt;

  int get percent => (fraction * 100).round();

  factory ReadingProgress.fromMap(Map<dynamic, dynamic> map) => ReadingProgress(
    page: (map['pageNumber'] as num?)?.toInt() ?? 1,
    fraction: (map['fraction'] as num?)?.toDouble() ?? 0,
    offset: (map['offset'] as num?)?.toDouble() ?? 0,
    updatedAt: map['updatedAt']?.toString() ?? '',
  );

  Map<String, Object> toMap() => {
    'pageNumber': page,
    'fraction': fraction,
    'offset': offset,
    'updatedAt': updatedAt,
  };
}

class Bookmark {
  const Bookmark({required this.position, this.note = ''});

  /// PDF page number, or an encoded chapter position (see [encode]).
  final int position;
  final String note;

  static const _scale = 10000;

  static int encode(int chapter, double offset) =>
      chapter * _scale + (offset.clamp(0, 1) * (_scale - 1)).round();

  int get chapter => position ~/ _scale;
  double get offset => (position % _scale) / (_scale - 1);
}

/// Key for a calendar day in the reader's own time zone, e.g. 2026-03-09.
String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Consecutive days with reading, ending today, or yesterday if nothing has
/// been read yet today.
int readingStreak(Map<String, int> secondsByDay, DateTime now) {
  bool read(DateTime d) => (secondsByDay[dayKey(d)] ?? 0) > 0;
  var day = DateTime(now.year, now.month, now.day);
  if (!read(day)) day = DateTime(day.year, day.month, day.day - 1);
  var streak = 0;
  while (read(day)) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}
