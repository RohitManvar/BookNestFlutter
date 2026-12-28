import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/book_text.dart';

/// Part of a paragraph, or of the chapter title, that sits on one page.
class Piece {
  const Piece(this.text, {this.title = false, this.ends = true});
  final String text;
  final bool title;

  /// Whether the paragraph ends here, and so has space after it.
  final bool ends;
}

/// One page of a chapter, covering its characters from [start] to [end].
class TextPage {
  const TextPage(this.pieces, this.start, this.end);
  final List<Piece> pieces;
  final int start;
  final int end;

  /// The first line of prose, to describe a bookmark by.
  String get excerpt =>
      pieces.where((p) => !p.title).firstOrNull?.text ?? pieces.first.text;
}

/// Everything page breaks depend on. Equal layouts break in the same places.
@immutable
class PageLayout {
  PageLayout({
    required this.width,
    required this.height,
    required this.columns,
    required TextStyle body,
    required TextStyle title,
    required this.scaler,
    // Text must be drawn exactly as measured, so nothing is inherited.
  }) : body = body.copyWith(inherit: false),
       title = title.copyWith(inherit: false);

  /// Size of one column of text.
  final double width;
  final double height;

  /// Pages shown side by side.
  final int columns;
  final TextStyle body;
  final TextStyle title;
  final TextScaler scaler;

  double get gap => body.fontSize! * .8;
  double get titleGap => body.fontSize! * 1.6;

  @override
  bool operator ==(Object other) =>
      other is PageLayout &&
      other.width == width &&
      other.height == height &&
      other.columns == columns &&
      other.body == body &&
      other.title == title &&
      other.scaler == scaler;

  @override
  int get hashCode => Object.hash(width, height, columns, body, title, scaler);
}

/// Breaks chapters into pages at line ends, keeping the ones already done.
class Pager {
  Pager(this.text, this.layout);
  final BookText text;
  final PageLayout layout;
  final _done = <int, List<TextPage>>{};

  List<TextPage> pages(int chapter) =>
      _done[chapter] ??= _break(text.chapters[chapter]);

  /// A view is what is on screen at once: one page, or two side by side.
  int views(int chapter) => (pages(chapter).length / layout.columns).ceil();

  List<TextPage> view(int chapter, int index) =>
      pages(chapter).skip(index * layout.columns).take(layout.columns).toList();

  /// The view holding a position from 0 to 1 within the chapter.
  int viewAt(int chapter, double position) {
    final at = (position * text.chapters[chapter].length).round();
    if (at <= 0) return 0;
    final page = pages(chapter).lastIndexWhere((p) => p.start <= at);
    return (page < 0 ? 0 : page) ~/ layout.columns;
  }

  /// Where a view starts, from 0 to 1 within the chapter.
  double positionOf(int chapter, int index) {
    final length = text.chapters[chapter].length;
    return length == 0 ? 0 : view(chapter, index).first.start / length;
  }

  List<TextPage> _break(Chapter chapter) {
    final pages = <TextPage>[];
    var pieces = <Piece>[];
    var used = 0.0, pageStart = 0, before = 0;

    void turn(int at) {
      pages.add(TextPage(pieces, pageStart, at));
      pieces = [];
      used = 0;
      pageStart = at;
    }

    void add(String text, {required bool title}) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: title ? layout.title : layout.body),
        textDirection: TextDirection.ltr,
        textScaler: layout.scaler,
      )..layout(maxWidth: layout.width);
      var from = 0, top = 0.0;
      for (final line in painter.computeLineMetrics()) {
        // Half a pixel of slack for rounding.
        final full = used + line.height > layout.height - .5;
        if (full && (pieces.isNotEmpty || top > 0)) {
          final at = painter
              .getPositionForOffset(Offset(0, top + line.height / 2))
              .offset;
          if (at > from) {
            pieces.add(
              Piece(
                text.substring(from, at).trimRight(),
                title: title,
                ends: false,
              ),
            );
          }
          turn(title ? 0 : before + at);
          from = at;
        }
        used += line.height;
        top += line.height;
      }
      painter.dispose();
      pieces.add(Piece(text.substring(from), title: title));
      used += title ? layout.titleGap : layout.gap;
    }

    add(chapter.title, title: true);
    for (final p in chapter.paragraphs) {
      add(p, title: false);
      before += p.length;
    }
    turn(before);
    return pages;
  }
}

/// Swipes between the views of one chapter. The first view of the next chapter
/// and the last of the previous one sit at either end, so that turning into
/// another chapter is seamless.
class PagedChapter extends StatefulWidget {
  const PagedChapter({
    super.key,
    required this.pager,
    required this.chapter,
    required this.position,
    required this.padding,
    required this.onMoved,
    required this.onChapter,
    required this.onSelected,
    required this.end,
  });

  final Pager pager;
  final int chapter;
  final double position;
  final EdgeInsets padding;
  final ValueChanged<double> onMoved;

  /// Another chapter has come to rest on screen, at this position.
  final void Function(int chapter, double position) onChapter;
  final ValueChanged<String> onSelected;

  /// Follows the last page of the book.
  final Widget end;

  @override
  State<PagedChapter> createState() => PagedChapterState();
}

class PagedChapterState extends State<PagedChapter> {
  late final int _views = widget.pager.views(widget.chapter);
  late final int _lead = widget.chapter > 0 ? 1 : 0;
  late int _target =
      _lead + widget.pager.viewAt(widget.chapter, widget.position);
  late final _controller = PageController(initialPage: _target);

  Drag? _drag;

  bool get _lastChapter =>
      widget.chapter == widget.pager.text.chapters.length - 1;

  /// On the closing page, after the text.
  bool get atEnd => _lastChapter && _target == _lead + _views;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void turn(int by) {
    final next = (_target + by).clamp(0, _lead + _views);
    if (next == _target) return;
    _target = next;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(next);
    } else {
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  bool _settled(ScrollEndNotification n) {
    // Ignores text fields and the like inside a page.
    if (n.depth != 0 || !_controller.hasClients) return false;
    _target = _controller.page!.round();
    final chapter = widget.chapter;
    if (_target < _lead) {
      final last = widget.pager.views(chapter - 1) - 1;
      final position = widget.pager.positionOf(chapter - 1, last);
      Future.microtask(() => widget.onChapter(chapter - 1, position));
    } else if (_target == _lead + _views && !_lastChapter) {
      Future.microtask(() => widget.onChapter(chapter + 1, 0));
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollEndNotification>(
        onNotification: _settled,
        child: PageView.builder(
          controller: _controller,
          itemCount: _lead + _views + 1,
          onPageChanged: (i) {
            final view = i - _lead;
            if (view < 0 || view >= _views) return;
            widget.onMoved(widget.pager.positionOf(widget.chapter, view));
          },
          itemBuilder: (context, i) {
            final view = i - _lead;
            if (view < 0) {
              final chapter = widget.chapter - 1;
              return _view(context, chapter, widget.pager.views(chapter) - 1);
            }
            if (view < _views) return _view(context, widget.chapter, view);
            return _lastChapter
                ? widget.end
                : _view(context, widget.chapter + 1, 0);
          },
        ),
      );

  /// Text selection claims sideways drags on most touch screens before the page
  /// view can. Being innermost, this gets them first and passes them on. Holding
  /// down still selects.
  Widget _swipe(Widget child) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    supportedDevices: const {PointerDeviceKind.touch, PointerDeviceKind.stylus},
    onHorizontalDragStart: (d) =>
        _drag = _controller.position.drag(d, () => _drag = null),
    onHorizontalDragUpdate: (d) => _drag?.update(d),
    onHorizontalDragEnd: (d) => _drag?.end(d),
    onHorizontalDragCancel: () => _drag?.cancel(),
    child: child,
  );

  Widget _view(BuildContext context, int chapter, int index) {
    final layout = widget.pager.layout;
    final pages = widget.pager.view(chapter, index);
    final note = context.text.bodySmall!.copyWith(color: context.colors.muted);
    final total = widget.pager.views(chapter);
    return Stack(
      children: [
        Padding(
          padding: widget.padding,
          child: SelectionArea(
            onSelectionChanged: (c) =>
                widget.onSelected(c?.plainText.trim() ?? ''),
            child: _swipe(
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < layout.columns; i++) ...[
                    if (i > 0) const SizedBox(width: columnGap),
                    SizedBox(
                      width: layout.width,
                      child: i < pages.length ? _page(layout, pages[i]) : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        // A new chapter already has its title on the page.
        if (index > 0)
          Positioned(
            top: widget.padding.top - 36,
            left: 64,
            right: 64,
            child: Text(
              widget.pager.text.chapters[chapter].title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: note,
            ),
          ),
        Positioned(
          bottom: widget.padding.bottom - 36,
          left: 0,
          right: 0,
          child: Text(
            '${index + 1} of $total',
            textAlign: TextAlign.center,
            textScaler: TextScaler.noScaling,
            style: note,
          ),
        ),
      ],
    );
  }

  Widget _page(PageLayout layout, TextPage page) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, p) in page.pieces.indexed)
        Padding(
          padding: EdgeInsets.only(
            // Space after the last line may not fit, and is not needed.
            bottom: !p.ends || i == page.pieces.length - 1
                ? 0
                : p.title
                ? layout.titleGap
                : layout.gap,
          ),
          child: Semantics(
            header: p.title,
            child: Text(
              p.text,
              textScaler: layout.scaler,
              style: p.title ? layout.title : layout.body,
            ),
          ),
        ),
    ],
  );
}

/// Space between two facing pages.
const columnGap = 72.0;
