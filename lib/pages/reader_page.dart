import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../core/router.dart';
import '../providers/book_provider.dart';
import '../providers/library_provider.dart';
import '../widgets/common.dart';
import 'pdf_reader.dart';
import 'text_reader.dart';

/// Opens a book in the right reader once its data and the saved place are in.
class ReaderPage extends ConsumerWidget {
  const ReaderPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(booksProvider);
    final book = ref.watch(bookProvider(id));
    final loading = ref.watch(userDataProvider.select((s) => s.isLoading));
    final owned = ref.watch(
      userDataProvider.select((s) => s.library.contains(id)),
    );

    if (loading || (book == null && books.isLoading)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (book == null || !book.canRead || !(book.isFree || owned)) {
      return Scaffold(
        appBar: AppBar(),
        body: book == null && books.hasError
            ? Notice.offline(onRetry: () => ref.invalidate(booksProvider))
            : Notice(
                icon: LucideIcons.bookX,
                title: 'Can’t open this book',
                message: book != null && book.canRead
                    ? 'It isn’t in your library yet.'
                    : 'It isn’t available to read.',
                action: 'Go back',
                onAction: () =>
                    context.canPop() ? context.pop() : context.go(Routes.home),
              ),
      );
    }
    final chapter = int.tryParse(
      GoRouterState.of(context).uri.queryParameters['chapter'] ?? '',
    );
    return book.hasText
        ? TextReader(book: book, startChapter: chapter)
        : PdfReader(book: book);
  }
}

/// Adds the book to the shelf and counts time actually spent reading. Both
/// readers use it.
mixin ReadingSession<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  // Held because `ref` cannot be used while disposing.
  late final UserDataNotifier user = ref.read(userDataProvider.notifier);
  DateTime? _lastActivity;

  /// A page left open longer than this is assumed to be unattended.
  static const maxIdle = Duration(minutes: 2);

  void startSession(Book book) {
    _lastActivity = DateTime.now();
    Future.microtask(() => user.addToLibrary(book.id));
  }

  /// Call when the reader moves. Credits the time since the last move.
  void recordActivity() {
    final now = DateTime.now();
    final last = _lastActivity;
    if (last == null) {
      _lastActivity = now;
      return;
    }
    final spent = now.difference(last);
    // Batches writes: scrolling reports many moves a second.
    if (spent < const Duration(seconds: 10)) return;
    _lastActivity = now;
    user.addReadingTime(spent > maxIdle ? maxIdle : spent);
  }

  void endSession() {
    final last = _lastActivity;
    _lastActivity = null;
    if (last == null) return;
    final spent = DateTime.now().difference(last);
    // Providers cannot change while the tree is being torn down.
    Future.microtask(
      () => user.addReadingTime(spent > maxIdle ? maxIdle : spent),
    );
  }
}
