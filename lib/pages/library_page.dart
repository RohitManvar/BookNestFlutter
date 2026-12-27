import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../core/format.dart';
import '../core/router.dart';
import '../providers/book_provider.dart';
import '../providers/library_provider.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';

enum _Tab {
  reading('Reading'),
  saved('Saved'),
  finished('Finished');

  const _Tab(this.label);
  final String label;
}

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  _Tab _tab = _Tab.reading;

  Future<void> _act(Future<bool> action, String done) async {
    final ok = await action;
    if (mounted) toast(context, ok ? done : saveFailed);
  }

  @override
  Widget build(BuildContext context) {
    final pad = gutter(context, max: 760);
    final user = ref.watch(userDataProvider);
    final async = ref.watch(booksProvider);
    final byId = {for (final b in async.value ?? const <Book>[]) b.id: b};
    final ids = switch (_tab) {
      _Tab.reading => user.reading,
      _Tab.saved => user.favorites.reversed.toList(),
      _Tab.finished => user.completed.reversed.toList(),
    };
    final books = [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, 20, pad, 32),
          children: [
            Text('Library', style: context.text.headlineMedium),
            const SizedBox(height: 16),
            SegmentedButton<_Tab>(
              showSelectedIcon: false,
              segments: [
                for (final t in _Tab.values)
                  ButtonSegment(value: t, label: Text(t.label)),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
            const SizedBox(height: 12),
            if (user.failed || (async.hasError && byId.isEmpty))
              Notice.offline(
                onRetry: () {
                  ref.invalidate(booksProvider);
                  ref.read(userDataProvider.notifier).refresh();
                },
              )
            else if (user.isLoading || (async.isLoading && byId.isEmpty))
              const Padding(
                padding: EdgeInsets.all(64),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (books.isEmpty)
              _empty()
            else
              for (final b in books) _row(b, user),
          ],
        ),
      ),
    );
  }

  Widget _empty() {
    final (icon, title, message) = switch (_tab) {
      _Tab.reading => (
        LucideIcons.bookOpen,
        'Nothing on the go',
        'Books you start reading are kept here, with your place saved.',
      ),
      _Tab.saved => (
        LucideIcons.bookmark,
        'Nothing saved',
        'Save a book to read later and it will wait for you here.',
      ),
      _Tab.finished => (
        LucideIcons.checkCircle,
        'No finished books yet',
        'When you reach the last page, the book moves here.',
      ),
    };
    return Notice(
      icon: icon,
      title: title,
      message: message,
      action: 'Find a book',
      onAction: () => context.go(Routes.discover),
    );
  }

  Widget _row(Book book, UserDataState user) {
    final p = user.progress[book.id];
    final notifier = ref.read(userDataProvider.notifier);
    final finished = user.completed.contains(book.id);
    return InkWell(
      onTap: () => context.push(Routes.book(book.id)),
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            BookCover(book, width: 68, saved: user.favorites.contains(book.id)),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(book.author, style: context.text.bodySmall),
                  if (_tab == _Tab.reading) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: p?.fraction ?? 0,
                              semanticsLabel: 'Reading progress',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${p?.percent ?? 0}%',
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ] else if (book.minutes > 0) ...[
                    const SizedBox(height: 6),
                    Text(
                      roughDuration(book.minutes),
                      style: context.text.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            PopupMenuButton<VoidCallback>(
              tooltip: 'Options for ${book.title}',
              icon: const Icon(LucideIcons.moreVertical, size: 20),
              onSelected: (run) => run(),
              itemBuilder: (_) => [
                if (book.canRead)
                  PopupMenuItem(
                    value: () => context.push(Routes.read(book.id)),
                    child: const Text('Read'),
                  ),
                if (_tab == _Tab.saved)
                  PopupMenuItem(
                    value: () => _act(
                      notifier.toggleFavorite(book.id),
                      'Removed from Saved.',
                    ),
                    child: const Text('Remove from Saved'),
                  )
                else ...[
                  PopupMenuItem(
                    value: () => _act(
                      notifier.setCompleted(book.id, !finished),
                      finished ? 'Moved to Reading.' : 'Moved to Finished.',
                    ),
                    child: Text(
                      finished ? 'Move to Reading' : 'Mark as finished',
                    ),
                  ),
                  // Removing a paid book would lose the reader's purchase.
                  if (book.isFree && !finished)
                    PopupMenuItem(
                      value: () => _act(
                        notifier.removeFromLibrary(book.id),
                        'Removed from your library.',
                      ),
                      child: const Text('Remove from library'),
                    ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
