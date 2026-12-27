import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../app_theme.dart';
import '../core/router.dart';
import '../providers/book_provider.dart';
import '../providers/download_provider.dart';
import '../providers/library_provider.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'reader_page.dart';

class PdfReader extends ConsumerStatefulWidget {
  const PdfReader({super.key, required this.book});
  final Book book;

  @override
  ConsumerState<PdfReader> createState() => _PdfReaderState();
}

class _PdfReaderState extends ConsumerState<PdfReader> with ReadingSession {
  final _pdf = PdfViewerController();
  late int _page =
      ref.read(userDataProvider).progress[widget.book.id]?.page ?? 1;
  late final int _startPage = _page;
  int _pages = 0;
  int _attempt = 0;
  bool _failed = false;
  List<Bookmark> _bookmarks = const [];

  String? get _uid => ref.read(authStateProvider).value?.uid;

  @override
  void initState() {
    super.initState();
    startSession(widget.book);
    _loadBookmarks();
  }

  @override
  void dispose() {
    endSession();
    _pdf.dispose();
    super.dispose();
  }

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

  Future<void> _toggleBookmark() async {
    final uid = _uid;
    if (uid == null) return;
    final repo = ref.read(userRepositoryProvider);
    try {
      _bookmarks.any((b) => b.position == _page)
          ? await repo.removeBookmark(uid, widget.book.id, _page)
          : await repo.addBookmark(uid, widget.book.id, _page, null);
      await _loadBookmarks();
    } catch (_) {
      if (mounted) toast(context, saveFailed);
    }
  }

  void _onPage(PdfPageChangedDetails d) {
    setState(() => _page = d.newPageNumber);
    recordActivity();
    if (_pages == 0) return;
    user.saveProgress(
      widget.book.id,
      ReadingProgress(
        page: _page,
        fraction: _page / _pages,
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  Future<String?> _ask(String title, String action, {bool number = false}) {
    var value = '';
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          autofocus: true,
          keyboardType: number ? TextInputType.number : null,
          decoration: InputDecoration(hintText: number ? '1 to $_pages' : null),
          onChanged: (v) => value = v,
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, value),
            child: Text(action),
          ),
        ],
      ),
    );
  }

  Future<void> _jump() async {
    final page = int.tryParse(
      await _ask('Go to page', 'Go', number: true) ?? '',
    );
    if (page == null || !mounted) return;
    if (page < 1 || page > _pages) {
      toast(context, 'Choose a page from 1 to $_pages.');
    } else {
      _pdf.jumpToPage(page);
    }
  }

  Future<void> _search() async {
    final text = (await _ask('Find in book', 'Find'))?.trim() ?? '';
    if (text.isNotEmpty) _pdf.searchText(text);
  }

  void _showBookmarks() => showModalBottomSheet<void>(
    context: context,
    builder: (sheet) => _bookmarks.isEmpty
        ? const Notice(
            icon: LucideIcons.bookmark,
            title: 'No bookmarks',
            message:
                'Tap the bookmark at the top of the page to mark your place.',
          )
        : ListView(
            shrinkWrap: true,
            children: [
              for (final b in _bookmarks)
                ListTile(
                  leading: const Ribbon(width: 10, length: 1.7),
                  title: Text('Page ${b.position}'),
                  onTap: () {
                    Navigator.pop(sheet);
                    _pdf.jumpToPage(b.position);
                  },
                ),
            ],
          ),
  );

  @override
  Widget build(BuildContext context) {
    final marked = _bookmarks.any((b) => b.position == _page);
    final ready = _pages > 0;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(Routes.book(widget.book.id)),
        ),
        title: Text(widget.book.title, style: context.text.titleMedium),
        actions: [
          IconButton(
            tooltip: 'Find in book',
            onPressed: ready ? _search : null,
            icon: const Icon(LucideIcons.search, size: 21),
          ),
          IconButton(
            tooltip: 'Bookmarks',
            onPressed: _showBookmarks,
            icon: const Icon(LucideIcons.list, size: 22),
          ),
          IconButton(
            tooltip: marked ? 'Remove bookmark' : 'Bookmark this page',
            onPressed: ready ? _toggleBookmark : null,
            icon: marked
                ? const Ribbon(width: 14, length: 1.5)
                : const Icon(LucideIcons.bookmark, size: 21),
          ),
        ],
      ),
      body: _failed
          ? Notice.offline(
              onRetry: () => setState(() {
                _failed = false;
                _attempt++;
              }),
            )
          : _viewer(),
      bottomNavigationBar: ready && !_failed
          ? SafeArea(
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: _page > 1 ? _pdf.previousPage : null,
                    icon: const Icon(LucideIcons.chevronLeft),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: _jump,
                      child: Text('Page $_page of $_pages'),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: _page < _pages ? _pdf.nextPage : null,
                    icon: const Icon(LucideIcons.chevronRight),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Widget _viewer() {
    final key = ValueKey(_attempt);
    void loaded(PdfDocumentLoadedDetails d) =>
        setState(() => _pages = d.document.pages.count);
    void failed(PdfDocumentLoadFailedDetails _) =>
        setState(() => _failed = true);
    final local = ref.watch(downloadProvider)[widget.book.id]?.localPath;
    return local != null
        ? SfPdfViewer.file(
            File(local),
            key: key,
            controller: _pdf,
            initialPageNumber: _startPage,
            onDocumentLoaded: loaded,
            onDocumentLoadFailed: failed,
            onPageChanged: _onPage,
          )
        : SfPdfViewer.network(
            widget.book.pdfUrl!.trim(),
            key: key,
            controller: _pdf,
            initialPageNumber: _startPage,
            onDocumentLoaded: loaded,
            onDocumentLoadFailed: failed,
            onPageChanged: _onPage,
          );
  }
}
