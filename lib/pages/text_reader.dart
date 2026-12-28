import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../core/format.dart';
import '../core/router.dart';
import '../models/book_text.dart';
import '../models/diary_entry.dart';
import '../providers/book_provider.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/pager.dart';
import '../widgets/reviews.dart';
import 'reader_page.dart';

/// Reflowable reader. Chapters are either split into pages that turn, or
/// scroll as one long page each.
class TextReader extends ConsumerStatefulWidget {
  const TextReader({super.key, required this.book, this.startChapter});
  final Book book;

  /// Opens at this chapter (from 1) instead of the saved place.
  final int? startChapter;

  @override
  ConsumerState<TextReader> createState() => _TextReaderState();
}

class _TextReaderState extends ConsumerState<TextReader>
    with ReadingSession, WidgetsBindingObserver {
  final _scroll = ScrollController();
  final _selection = ValueNotifier('');
  final _position = ValueNotifier(0.0); // 0 to 1 within the chapter
  Timer? _saveTimer;
  BookText? _text;
  int _chapter = 0;
  bool _controls = true;
  List<Bookmark> _bookmarks = const [];
  Offset? _tapStart;
  bool _hadSelection = false;

  /// Null while scrolling rather than turning pages.
  Pager? _pager;
  var _pages = GlobalKey<PagedChapterState>();
  DateTime _lastWheel = DateTime(0);

  String? get _uid => ref.read(authStateProvider).value?.uid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    startSession(widget.book);
    _scroll.addListener(_onScroll);
    _loadBookmarks();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_saveTimer?.isActive ?? false) {
      _saveTimer!.cancel();
      final progress = _progress();
      Future.microtask(() => user.saveProgress(widget.book.id, progress));
    }
    endSession();
    _scroll.dispose();
    _selection.dispose();
    _position.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      recordActivity();
    } else if (state == AppLifecycleState.paused) {
      endSession();
      _save();
    }
  }

  // ── Position ──────────────────────────────────────────────────────────────

  void _open(BookText text) {
    _text = text;
    final saved = ref.read(userDataProvider).progress[widget.book.id];
    final start = widget.startChapter ?? saved?.page ?? 1;
    _chapter = (start - 1).clamp(0, text.chapters.length - 1);
    final offset = widget.startChapter == null ? saved?.offset ?? 0.0 : 0.0;
    _position.value = offset;
    _restore(offset);
  }

  /// Scrolls to [offset] once the chapter has been laid out.
  void _restore(double offset) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent * offset);
    });
  }

  void _onScroll() {
    final p = _scroll.position;
    if (p.maxScrollExtent <= 0) return;
    _moved((p.pixels / p.maxScrollExtent).clamp(0.0, 1.0));
  }

  void _moved(double position) {
    _position.value = position;
    recordActivity();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _save);
  }

  ReadingProgress _progress() => ReadingProgress(
    page: _chapter + 1,
    fraction: _text!.fractionAt(_chapter, _position.value),
    offset: _position.value,
    updatedAt: DateTime.now().toIso8601String(),
  );

  void _save() {
    if (_text != null) user.saveProgress(widget.book.id, _progress());
  }

  void _goTo(int chapter, [double offset = 0]) {
    if (chapter < 0 || chapter >= _text!.chapters.length) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _chapter = chapter;
      _controls = true;
      _pages = GlobalKey();
    });
    _selection.value = '';
    _position.value = offset;
    _restore(offset);
    _save();
  }

  /// The reader turned a page into the next or previous chapter.
  void _crossed(int chapter, double position) {
    if (!mounted) return;
    setState(() {
      _chapter = chapter;
      _pages = GlobalKey();
    });
    _moved(position);
  }

  void _turn(int by) {
    if (_pager == null) return _goTo(_chapter + by);
    _selection.value = '';
    if (_controls) setState(() => _controls = false);
    _pages.currentState?.turn(by);
  }

  /// One page per turn of the wheel, however fine-grained its events are.
  void _onWheel(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || _pager == null) return;
    final now = DateTime.now();
    final d = e.scrollDelta;
    if (d.dy.abs() < 4 || d.dy.abs() < d.dx.abs()) return;
    final quiet = now.difference(_lastWheel).inMilliseconds > 180;
    _lastWheel = now;
    if (quiet) _turn(d.dy > 0 ? 1 : -1);
  }

  void _onTap(Offset at) {
    final x = at.dx / MediaQuery.sizeOf(context).width;
    if (_pager == null || (x > .28 && x < .72)) {
      setState(() => _controls = !_controls);
    } else if (!(_pages.currentState?.atEnd ?? false) || x < .5) {
      _turn(x < .5 ? -1 : 1);
    }
  }

  Future<void> _finish() async {
    _position.value = 1;
    _save();
    final ok = await user.setCompleted(widget.book.id, true);
    if (!mounted) return;
    if (!ok) return toast(context, saveFailed);
    final review = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('You finished ${widget.book.title}'),
        content: const Text('It’s now on your Finished shelf.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Close book'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Write a review'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (review ?? false) await showReviewSheet(context, widget.book, null);
    if (mounted) _leave();
  }

  void _leave() => context.canPop()
      ? context.pop()
      : context.go(Routes.book(widget.book.id));

  // ── Bookmarks and quotes ──────────────────────────────────────────────────

  Future<void> _loadBookmarks() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      final list = await ref
          .read(userRepositoryProvider)
          .fetchBookmarks(uid, widget.book.id);
      if (mounted) setState(() => _bookmarks = list);
    } catch (_) {
      // The reader still works without them; the list shows as empty.
    }
  }

  /// A bookmark on the part of the chapter currently on screen.
  Bookmark? _bookmarkHere(double position) {
    final pager = _pager;
    if (pager != null) {
      final view = pager.viewAt(_chapter, position);
      return _bookmarks
          .where(
            (b) =>
                b.chapter == _chapter &&
                pager.viewAt(_chapter, b.offset) == view,
          )
          .firstOrNull;
    }
    final p = _scroll.hasClients ? _scroll.position : null;
    // The bar is first built before the page has been laid out.
    final measured =
        p != null && p.hasViewportDimension && p.hasContentDimensions;
    final screen = !measured || p.maxScrollExtent <= 0
        ? 1.0
        : p.viewportDimension / p.maxScrollExtent;
    return _bookmarks
        .where(
          (b) =>
              b.chapter == _chapter &&
              (b.offset - position).abs() < (screen / 2).clamp(.002, 1),
        )
        .firstOrNull;
  }

  Future<void> _toggleBookmark() async {
    final uid = _uid;
    if (uid == null) return;
    final repo = ref.read(userRepositoryProvider);
    final here = _bookmarkHere(_position.value);
    try {
      if (here != null) {
        await repo.removeBookmark(uid, widget.book.id, here.position);
      } else {
        final pager = _pager;
        final passage = pager == null
            ? _text!.chapters[_chapter].paragraphAt(_position.value)
            : pager
                  .view(_chapter, pager.viewAt(_chapter, _position.value))
                  .first
                  .excerpt;
        HapticFeedback.lightImpact();
        await repo.addBookmark(
          uid,
          widget.book.id,
          Bookmark.encode(_chapter, _position.value),
          passage.length > 120 ? '${passage.substring(0, 120)}…' : passage,
        );
      }
      await _loadBookmarks();
    } catch (_) {
      if (mounted) toast(context, saveFailed);
    }
  }

  void _quote(String text) {
    _selection.value = '';
    context.push(
      Routes.journalNew,
      extra: DiaryEntry.empty(_uid ?? '').copyWith(
        quote: text.trim(),
        mood: DiaryMood.thoughtful,
        linkedBookId: widget.book.id,
        linkedBookTitle: widget.book.title,
        linkedPageNumber: _chapter + 1,
      ),
    );
  }

  // ── UI ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final dark = context.theme.brightness == Brightness.dark;
    final paper =
        settings.paper ?? (dark ? ReaderPaper.dusk : ReaderPaper.white);
    final base = paper.isDark ? AppTheme.dark : AppTheme.light;
    final muted = Color.lerp(paper.ink, paper.background, .28)!;
    final theme = base.copyWith(
      scaffoldBackgroundColor: paper.background,
      colorScheme: base.colorScheme.copyWith(
        surface: paper.background,
        onSurface: paper.ink,
      ),
      extensions: [
        AppColors(
          muted: muted,
          line: Color.lerp(paper.background, paper.ink, .16)!,
          ribbon: base.extension<AppColors>()!.ribbon,
        ),
      ],
      textTheme: base.textTheme.apply(
        bodyColor: paper.ink,
        displayColor: paper.ink,
      ),
    );

    // Keep the same passage on screen when the layout changes.
    ref.listen(settingsProvider, (a, b) {
      if (a?.fontSize != b.fontSize ||
          a?.lineHeight != b.lineHeight ||
          a?.font != b.font ||
          a?.paged != b.paged) {
        _restore(_position.value);
      }
    });

    final async = ref.watch(bookTextProvider(widget.book));
    if (async.value != null && _text == null) _open(async.value!);

    return Theme(
      data: theme,
      child: Builder(
        builder: (context) => AnnotatedRegion(
          value: paper.isDark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: Scaffold(
            body: _text != null
                ? LayoutBuilder(
                    builder: (context, box) {
                      _layOut(context, settings, box.biggest);
                      return _reader(context, settings);
                    },
                  )
                : async.hasError
                ? Notice(
                    icon: LucideIcons.bookX,
                    title: 'Couldn’t open this book',
                    message: 'Its text didn’t load. Try again.',
                    action: 'Try again',
                    onAction: () =>
                        ref.invalidate(bookTextProvider(widget.book)),
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }

  EdgeInsets _pagePadding(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    return EdgeInsets.only(top: insets.top + 60, bottom: insets.bottom + 60);
  }

  /// Works out where pages break for the current size and text settings.
  void _layOut(BuildContext context, Settings s, Size size) {
    if (!s.paged) {
      _pager = null;
      return;
    }
    final padding = _pagePadding(context);
    final measure = s.fontSize * 33;
    final side = size.width >= 840 ? 80.0 : 24.0;
    final room = size.width - side * 2;
    final columns = room >= s.fontSize * 50 + columnGap ? 2 : 1;
    final base = DefaultTextStyle.of(context).style;
    final bold = MediaQuery.boldTextOf(context)
        ? const TextStyle(fontWeight: FontWeight.bold)
        : null;
    final layout = PageLayout(
      width: math
          .min(measure, (room - columnGap * (columns - 1)) / columns)
          .floorToDouble(),
      height: size.height - padding.vertical,
      columns: columns,
      body: base.merge(_bodyStyle(context, s)).merge(bold),
      title: base.merge(_titleStyle(context, s)).merge(bold),
      scaler: MediaQuery.textScalerOf(context),
    );
    if (_pager?.layout == layout) return;
    _pager = Pager(_text!, layout);
    _pages = GlobalKey();
  }

  TextStyle _bodyStyle(BuildContext context, Settings s) => TextStyle(
    fontFamily: s.font.family,
    fontSize: s.fontSize,
    height: s.lineHeight,
    color: context.scheme.onSurface,
  );

  TextStyle _titleStyle(BuildContext context, Settings s) => context
      .text
      .headlineMedium!
      .copyWith(fontFamily: s.font.family, fontSize: s.fontSize * 1.6);

  Widget _reader(BuildContext context, Settings settings) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _turn(1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _turn(-1),
        if (_pager != null) ...{
          const SingleActivator(LogicalKeyboardKey.space): () => _turn(1),
          const SingleActivator(LogicalKeyboardKey.pageDown): () => _turn(1),
          const SingleActivator(LogicalKeyboardKey.pageUp): () => _turn(-1),
        },
        const SingleActivator(LogicalKeyboardKey.escape): _leave,
      },
      child: Focus(
        autofocus: true,
        child: Stack(
          children: [
            NotificationListener<UserScrollNotification>(
              onNotification: (n) {
                final show = switch (n.direction.name) {
                  // Swiping pages only ever puts the controls away.
                  'forward' => _pager == null,
                  'reverse' => false,
                  _ => _controls,
                };
                if (show != _controls) setState(() => _controls = show);
                return false;
              },
              // A plain Listener, so taps do not compete with text selection.
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerSignal: _onWheel,
                onPointerDown: (e) {
                  _tapStart = e.buttons == kSecondaryButton ? null : e.position;
                  _hadSelection = _selection.value.isNotEmpty;
                },
                onPointerUp: (e) {
                  final start = _tapStart;
                  _tapStart = null;
                  if (start == null ||
                      (e.kind != PointerDeviceKind.touch && _pager == null) ||
                      // This tap only dismisses the selection.
                      _hadSelection ||
                      _selection.value.isNotEmpty ||
                      (e.position - start).distance > 8) {
                    return;
                  }
                  // The page view lets go of the finger after this event, which
                  // would stop a turn already under way.
                  Future.microtask(() {
                    if (mounted) _onTap(e.position);
                  });
                },
                child: _pager == null
                    ? _page(context, settings)
                    : _pagedView(context, _pager!),
              ),
            ),
            _Bar(visible: _controls, top: true, child: _topBar(context)),
            _Bar(visible: _controls, top: false, child: _bottomBar(context)),
            if (_pager != null && context.isWide) ...[
              _arrow(context, -1),
              _arrow(context, 1),
            ],
            _quoteButton(),
          ],
        ),
      ),
    );
  }

  Widget _pagedView(BuildContext context, Pager pager) => PagedChapter(
    key: _pages,
    pager: pager,
    chapter: _chapter,
    position: _position.value,
    padding: _pagePadding(context),
    onMoved: (p) {
      _selection.value = '';
      _moved(p);
    },
    onChapter: _crossed,
    onSelected: (text) => _selection.value = text,
    end: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            BookCover(widget.book, width: 150),
            const SizedBox(height: 32),
            Text('The end', style: context.text.headlineMedium),
            const SizedBox(height: 24),
            FilledButton(onPressed: _finish, child: const Text('Finish book')),
          ],
        ),
      ),
    ),
  );

  /// Mouse readers have no edge to swipe from.
  Widget _arrow(BuildContext context, int by) => Positioned(
    top: 0,
    bottom: 0,
    left: by < 0 ? 16 : null,
    right: by > 0 ? 16 : null,
    child: Center(
      child: IconButton(
        tooltip: by < 0 ? 'Previous page' : 'Next page',
        onPressed: () => _turn(by),
        color: context.colors.muted,
        icon: Icon(
          by < 0 ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
          size: 26,
        ),
      ),
    ),
  );

  Widget _page(BuildContext context, Settings s) {
    final chapter = _text!.chapters[_chapter];
    final last = _chapter == _text!.chapters.length - 1;
    final body = _bodyStyle(context, s);
    final insets = MediaQuery.paddingOf(context);
    return Scrollbar(
      controller: _scroll,
      child: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(
          24,
          insets.top + 96,
          24,
          insets.bottom + 120,
        ),
        child: Center(
          child: ConstrainedBox(
            // Around 65 characters a line at any text size.
            constraints: BoxConstraints(maxWidth: s.fontSize * 33),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectionArea(
                  // A new chapter starts with nothing selected.
                  key: ValueKey(_chapter),
                  onSelectionChanged: (c) =>
                      _selection.value = c?.plainText.trim() ?? '',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          chapter.title,
                          style: _titleStyle(context, s),
                        ),
                      ),
                      SizedBox(height: s.fontSize * 1.6),
                      for (final p in chapter.paragraphs)
                        Padding(
                          padding: EdgeInsets.only(bottom: s.fontSize * .8),
                          child: Text(p, style: body),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: last
                      ? FilledButton(
                          onPressed: _finish,
                          child: const Text('Finish book'),
                        )
                      : OutlinedButton(
                          onPressed: () => _goTo(_chapter + 1),
                          child: Text(
                            'Next: ${_text!.chapters[_chapter + 1].title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: 'Close book',
        onPressed: _leave,
        icon: const Icon(LucideIcons.arrowLeft, size: 22),
      ),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          widget.book.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleMedium,
        ),
      ),
      IconButton(
        tooltip: 'Contents and bookmarks',
        onPressed: _showContents,
        icon: const Icon(LucideIcons.list, size: 22),
      ),
      IconButton(
        tooltip: 'Text settings',
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          // Leaves the page visible while adjusting it.
          barrierColor: Colors.black12,
          builder: (_) => const _TextSettings(),
        ),
        icon: const Icon(LucideIcons.type, size: 21),
      ),
      ValueListenableBuilder(
        valueListenable: _position,
        builder: (context, position, _) {
          final on = _bookmarkHere(position) != null;
          return IconButton(
            tooltip: on ? 'Remove bookmark' : 'Bookmark this page',
            onPressed: _toggleBookmark,
            icon: on
                ? const Ribbon(width: 14, length: 1.5)
                : const Icon(LucideIcons.bookmark, size: 21),
          );
        },
      ),
    ],
  );

  Widget _bottomBar(BuildContext context) {
    final chapters = _text!.chapters;
    return ValueListenableBuilder(
      valueListenable: _position,
      builder: (context, position, _) {
        final minutes = (chapters[_chapter].length * (1 - position) / 1300)
            .ceil();
        final fraction = _text!.fractionAt(_chapter, position);
        final pager = _pager;
        final pagesLeft = pager == null
            ? 0
            : pager.views(_chapter) - 1 - pager.viewAt(_chapter, position);
        final left = pager == null
            ? '${duration(minutes)} left in chapter'
            : pagesLeft == 0
            ? 'Last page of the chapter'
            : '${count(pagesLeft, 'page')} left in chapter';
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: fraction,
              minHeight: 3,
              semanticsLabel: 'Progress through the book',
            ),
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous chapter',
                  onPressed: _chapter > 0 ? () => _goTo(_chapter - 1) : null,
                  icon: const Icon(LucideIcons.chevronLeft, size: 22),
                ),
                Expanded(
                  child: Text(
                    '${(fraction * 100).round()}% · $left',
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall!.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next chapter',
                  onPressed: _chapter < chapters.length - 1
                      ? () => _goTo(_chapter + 1)
                      : null,
                  icon: const Icon(LucideIcons.chevronRight, size: 22),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _quoteButton() => Positioned(
    left: 0,
    right: 0,
    bottom: MediaQuery.paddingOf(context).bottom + 72,
    child: ValueListenableBuilder(
      valueListenable: _selection,
      builder: (context, text, _) => text.isEmpty
          ? const SizedBox()
          : Center(
              child: FilledButton.icon(
                onPressed: () => _quote(text),
                icon: const Icon(LucideIcons.edit3, size: 18),
                label: const Text('Save to journal'),
              ),
            ),
    ),
  );

  void _showContents() {
    final chapters = _text!.chapters;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) {
        void go(int chapter, [double offset = 0]) {
          Navigator.pop(sheet);
          _goTo(chapter, offset);
        }

        return DefaultTabController(
          length: 2,
          child: FractionallySizedBox(
            heightFactor: .8,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'Contents'),
                    Tab(text: 'Bookmarks'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      ListView.builder(
                        // Opens with the current chapter in view.
                        controller: ScrollController(
                          initialScrollOffset:
                              (_chapter - 3).clamp(0, 999) * 52,
                        ),
                        itemExtent: 52,
                        itemCount: chapters.length,
                        itemBuilder: (context, i) => ListTile(
                          selected: i == _chapter,
                          title: Text(
                            chapters[i].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: i == _chapter
                              ? const Ribbon(width: 10, length: 1.7)
                              : null,
                          onTap: () => go(i),
                        ),
                      ),
                      _bookmarks.isEmpty
                          ? const Notice(
                              icon: LucideIcons.bookmark,
                              title: 'No bookmarks',
                              message:
                                  'Tap the bookmark at the top of the page to '
                                  'mark your place.',
                            )
                          : ListView(
                              children: [
                                for (final b in _bookmarks)
                                  if (b.chapter < chapters.length)
                                    ListTile(
                                      title: Text(
                                        b.note,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      subtitle: Text(chapters[b.chapter].title),
                                      onTap: () => go(b.chapter, b.offset),
                                    ),
                              ],
                            ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A control bar that slides off its edge of the screen.
class _Bar extends StatelessWidget {
  const _Bar({required this.visible, required this.top, required this.child});
  final bool visible;
  final bool top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top ? 0 : null,
      bottom: top ? null : 0,
      left: 0,
      right: 0,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : Offset(0, top ? -1 : 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        child: ExcludeFocus(
          excluding: !visible,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Material(
                color: context.scheme.surface.withValues(alpha: .86),
                child: SafeArea(
                  top: top,
                  bottom: !top,
                  child: Padding(
                    padding: top
                        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 4)
                        : EdgeInsets.zero,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TextSettings extends ConsumerWidget {
  const _TextSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final dark = context.theme.brightness == Brightness.dark;
    final paper = s.paper ?? (dark ? ReaderPaper.dusk : ReaderPaper.white);
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(text, style: context.text.labelMedium),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Page', style: context.text.labelMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final p in ReaderPaper.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Semantics(
                        button: true,
                        selected: p == paper,
                        child: Material(
                          color: p.background,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radius,
                            ),
                            side: BorderSide(
                              color: p == paper
                                  ? context.scheme.primary
                                  : context.colors.line,
                              width: p == paper ? 2.5 : 1,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radius,
                            ),
                            onTap: () =>
                                notifier.update((s) => s.copyWith(paper: p)),
                            child: SizedBox(
                              height: 56,
                              child: Center(
                                child: Text(
                                  p.label,
                                  style: context.text.labelMedium!.copyWith(
                                    color: p.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            label('Typeface'),
            Segments(
              options: {for (final f in ReaderFont.values) f: f.label},
              fontFor: (f) => f.family,
              selected: s.font,
              onChanged: (v) => notifier.update((s) => s.copyWith(font: v)),
            ),
            label('Text size'),
            Slider(
              value: s.fontSize,
              min: Settings.minFontSize,
              max: Settings.maxFontSize,
              divisions: (Settings.maxFontSize - Settings.minFontSize).round(),
              label: '${s.fontSize.round()}',
              onChanged: (v) => notifier.update((s) => s.copyWith(fontSize: v)),
            ),
            label('Line spacing'),
            Segments(
              options: {1.4: 'Tight', 1.6: 'Normal', 1.9: 'Loose'},
              selected: s.lineHeight,
              onChanged: (v) =>
                  notifier.update((s) => s.copyWith(lineHeight: v)),
            ),
            label('Movement'),
            Segments(
              options: const {true: 'Turn pages', false: 'Scroll'},
              selected: s.paged,
              onChanged: (v) => notifier.update((s) => s.copyWith(paged: v)),
            ),
          ],
        ),
      ),
    );
  }
}
