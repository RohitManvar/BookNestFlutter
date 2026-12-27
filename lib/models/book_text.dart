class Chapter {
  const Chapter(this.title, this.paragraphs);
  final String title;
  final List<String> paragraphs;

  int get length => paragraphs.fold(0, (sum, p) => sum + p.length);

  /// The paragraph found [offset] (0 to 1) of the way through the chapter.
  String paragraphAt(double offset) {
    final target = length * offset;
    var seen = 0;
    for (final p in paragraphs) {
      seen += p.length;
      if (seen > target) return p;
    }
    return paragraphs.isEmpty ? '' : paragraphs.last;
  }
}

/// The full text of a book, split into chapters so it can reflow.
class BookText {
  BookText(this.chapters);

  factory BookText.fromJson(Map<String, dynamic> json) => BookText([
    for (final c in json['chapters'] as List)
      Chapter(
        c['title'] as String,
        (c['paragraphs'] as List).cast<String>(),
      ),
  ]);

  final List<Chapter> chapters;
  late final int length = chapters.fold(0, (sum, c) => sum + c.length);

  /// How far through the whole book a position in one chapter is, 0 to 1.
  double fractionAt(int chapter, double offset) {
    if (length == 0) return 0;
    final before = chapters.take(chapter).fold(0, (sum, c) => sum + c.length);
    return ((before + chapters[chapter].length * offset) / length).clamp(0, 1);
  }
}
