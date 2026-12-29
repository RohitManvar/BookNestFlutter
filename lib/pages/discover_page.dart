import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../core/format.dart';
import '../providers/book_provider.dart';
import '../widgets/common.dart';

enum BookSort {
  title('Title'),
  shortest('Shortest first'),
  oldest('Oldest first');

  const BookSort(this.label);
  final String label;
}

/// Books matching every word of [query] in the title, author, genre or
/// description, with title and author matches first.
List<Book> searchBooks(
  List<Book> books, {
  String query = '',
  String? genre,
  BookSort sort = BookSort.title,
}) {
  final words = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty);
  bool strong(Book b) {
    final text = '${b.title} ${b.author}'.toLowerCase();
    return words.every(text.contains);
  }

  int rank(Book a, Book b) => switch (sort) {
    BookSort.title => a.title.compareTo(b.title),
    // Unknown lengths and dates go last.
    BookSort.shortest => (a.words == 0 ? 1 << 30 : a.words).compareTo(
      b.words == 0 ? 1 << 30 : b.words,
    ),
    BookSort.oldest => (a.year ?? 9999).compareTo(b.year ?? 9999),
  };

  return books.where((b) {
    if (genre != null && b.category != genre) return false;
    final text = '${b.title} ${b.author} ${b.category} ${b.description ?? ''}'
        .toLowerCase();
    return words.every(text.contains);
  }).toList()..sort((a, b) {
    if (words.isNotEmpty && strong(a) != strong(b)) return strong(a) ? -1 : 1;
    return rank(a, b);
  });
}

class DiscoverPage extends ConsumerStatefulWidget {
  const DiscoverPage({super.key});

  @override
  ConsumerState<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends ConsumerState<DiscoverPage> {
  final _query = TextEditingController();
  String? _genre;
  BookSort _sort = BookSort.title;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _query.clear();
    _genre = null;
  });

  @override
  Widget build(BuildContext context) {
    final pad = gutter(context);
    final async = ref.watch(booksProvider);
    final all = async.value ?? const <Book>[];
    final genres = {for (final b in all) b.category}.toList()..sort();
    final results = searchBooks(
      all,
      query: _query.text,
      genre: _genre,
      sort: _sort,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(pad, 20, pad, 14),
              sliver: SliverList.list(
                children: [
                  Text('Discover', style: context.text.headlineMedium),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _query,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Title, author or theme',
                      prefixIcon: const Icon(LucideIcons.search, size: 20),
                      suffixIcon: _query.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(LucideIcons.x, size: 20),
                              onPressed: () => setState(_query.clear),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            if (genres.length > 1)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: pad),
                    children: [
                      for (final g in genres)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(g),
                            selected: _genre == g,
                            onSelected: (on) =>
                                setState(() => _genre = on ? g : null),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (async.hasError && all.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Notice.offline(
                  onRetry: () => ref.invalidate(booksProvider),
                ),
              )
            else if (async.isLoading && all.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (results.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Notice(
                  icon: LucideIcons.searchX,
                  title: 'No matches',
                  message: 'Try fewer words, or look through every book.',
                  action: 'Show all books',
                  onAction: _clear,
                ),
              )
            else ...[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(pad, 14, pad - 12, 4),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          count(results.length, 'book'),
                          style: context.text.bodySmall,
                        ),
                      ),
                      PopupMenuButton<BookSort>(
                        tooltip: 'Sort books',
                        initialValue: _sort,
                        onSelected: (s) => setState(() => _sort = s),
                        itemBuilder: (_) => [
                          for (final s in BookSort.values)
                            PopupMenuItem(value: s, child: Text(s.label)),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Text(
                                _sort.label,
                                style: context.text.labelMedium,
                              ),
                              const SizedBox(width: 6),
                              const Icon(LucideIcons.chevronDown, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(pad, 4, pad, pageEnd(context)),
                sliver: SliverLayoutBuilder(
                  builder: (context, box) {
                    const gap = 20.0;
                    final width = box.crossAxisExtent;
                    final columns = (width / (context.isWide ? 180 : 150))
                        .floor()
                        .clamp(2, 6);
                    final cell = (width - gap * (columns - 1)) / columns;
                    return SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: gap,
                        mainAxisSpacing: 20,
                        mainAxisExtent: cell * 1.5 + captionHeight(context),
                      ),
                      itemCount: results.length,
                      itemBuilder: (_, i) {
                        final b = results[i];
                        return BookTile(
                          b,
                          width: cell,
                          caption: [
                            if (b.year != null) yearLabel(b.year!),
                            if (b.minutes > 0) roughDuration(b.minutes),
                          ].join(' · '),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
