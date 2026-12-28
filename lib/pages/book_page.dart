import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../app_theme.dart';
import '../core/app_config.dart';
import '../core/format.dart';
import '../core/router.dart';
import '../providers/book_provider.dart';
import '../providers/download_provider.dart';
import '../providers/library_provider.dart';
import '../providers/review_provider.dart';
import '../repositories/auth_repository.dart';
import '../services/payment_service.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/reviews.dart';

class BookPage extends ConsumerWidget {
  const BookPage({super.key, required this.id, this.coverTag});
  final String id;

  /// Tag of the cover that was tapped to get here.
  final String? coverTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(bookProvider(id));
    if (book != null) return _BookView(book, coverTag);
    final books = ref.watch(booksProvider);
    return Scaffold(
      appBar: AppBar(),
      body: books.isLoading
          ? const Center(child: CircularProgressIndicator())
          : books.hasError
          ? Notice.offline(onRetry: () => ref.invalidate(booksProvider))
          : Notice(
              icon: LucideIcons.bookX,
              title: 'Book not found',
              message: 'It may have been removed from the catalogue.',
              action: 'Browse books',
              onAction: () => context.go(Routes.discover),
            ),
    );
  }
}

class _BookView extends ConsumerStatefulWidget {
  const _BookView(this.book, this.coverTag);
  final Book book;
  final String? coverTag;

  @override
  ConsumerState<_BookView> createState() => _BookViewState();
}

class _BookViewState extends ConsumerState<_BookView> {
  final _scroll = ScrollController();

  /// The bar fills in, then names the book, as the header leaves the screen.
  bool _barFilled = false;
  bool _barTitled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final filled = _scroll.offset > 8, titled = _scroll.offset > 320;
      if (filled != _barFilled || titled != _barTitled) {
        setState(() {
          _barFilled = filled;
          _barTitled = titled;
        });
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final wide = context.isWide;
    final tint = bookTint(book);
    final saved = ref.watch(
      userDataProvider.select((s) => s.favorites.contains(book.id)),
    );
    // No sidebar on this screen, so gutters are computed from the full width.
    final width = MediaQuery.sizeOf(context).width;
    final pad = width > 960 ? (width - 880) / 2 : 24.0;
    final title = _Title(book, centered: !wide);
    final cover = BookCover(
      book,
      width: wide ? 250 : 204,
      saved: saved,
      tag: widget.coverTag,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: const IconThemeData(color: Colors.white, size: 22),
        flexibleSpace: AnimatedOpacity(
          opacity: _barFilled ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: ColoredBox(color: tint, child: const SizedBox.expand()),
        ),
        title: _barTitled
            ? Text(
                book.title,
                style: context.text.titleMedium!.copyWith(color: Colors.white),
              )
            : null,
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.home),
        ),
        actions: [
          IconButton(
            tooltip: saved ? 'Remove from Saved' : 'Save for later',
            onPressed: () async {
              HapticFeedback.lightImpact();
              final ok = await ref
                  .read(userDataProvider.notifier)
                  .toggleFavorite(book.id);
              if (!ok && context.mounted) toast(context, saveFailed);
            },
            icon: Icon(
              saved ? LucideIcons.bookmarkMinus : LucideIcons.bookmarkPlus,
            ),
          ),
          IconButton(
            tooltip: 'Share',
            onPressed: () => SharePlus.instance.share(
              ShareParams(
                text:
                    'I’m reading ${book.title} by ${book.author} on BookNest.',
              ),
            ),
            icon: const Icon(LucideIcons.share2),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Positioned.fill(child: CoverGlow(book)),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    pad,
                    MediaQuery.paddingOf(context).top + kToolbarHeight + 12,
                    pad,
                    40,
                  ),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            cover,
                            const SizedBox(width: 48),
                            Expanded(child: title),
                          ],
                        )
                      : SizedBox(
                          width: double.infinity,
                          child: Column(
                            children: [
                              cover,
                              const SizedBox(height: 28),
                              title,
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, 28, pad, 56),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (book.description != null)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Text(
                        book.description!,
                        style: context.text.bodyLarge!.copyWith(fontSize: 17),
                      ),
                    ),
                  if (book.coverCredit != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Cover: ${book.coverCredit}',
                      style: context.text.bodySmall,
                    ),
                  ],
                  if (book.pdfUrl != null && !book.hasText && !kIsWeb)
                    _Download(book),
                  if (book.hasText && book.chapters > 1) ...[
                    const SizedBox(height: 40),
                    _Contents(book),
                  ],
                  const SizedBox(height: 40),
                  Reviews(book),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Title extends ConsumerWidget {
  const _Title(this.book, {required this.centered});
  final Book book;
  final bool centered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final soft = Colors.white.withValues(alpha: .86);
    final align = centered ? TextAlign.center : TextAlign.start;
    final reviews = ref.watch(reviewsProvider(book.id)).value ?? const [];
    final rating = reviews.isEmpty
        ? null
        : reviews.fold(0.0, (sum, r) => sum + r.rating) / reviews.length;
    final facts = [
      if (book.year != null) yearLabel(book.year!),
      if (book.minutes > 0) '${roughDuration(book.minutes)} to read',
      if (book.chapters > 1) count(book.chapters, 'chapter'),
      if (book.pages > 0) count(book.pages, 'page'),
      if (rating != null) '${rating.toStringAsFixed(1)} ★',
    ];
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            book.title,
            textAlign: align,
            style: context.text.displaySmall!.copyWith(
              color: Colors.white,
              fontSize: centered ? 29 : 42,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          book.author,
          textAlign: align,
          style: context.text.bodyLarge!.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 6),
        Text(
          facts.join(' · '),
          textAlign: align,
          style: context.text.bodyMedium!.copyWith(color: soft),
        ),
        const SizedBox(height: 22),
        _MainAction(book),
      ],
    );
  }
}

/// Read, continue, buy, or an explanation when none of those is possible.
class _MainAction extends ConsumerStatefulWidget {
  const _MainAction(this.book);
  final Book book;

  @override
  ConsumerState<_MainAction> createState() => _MainActionState();
}

class _MainActionState extends ConsumerState<_MainAction> {
  PaymentService? _payments;

  @override
  void dispose() {
    _payments?.dispose();
    super.dispose();
  }

  Future<void> _buy() async {
    final book = widget.book;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    final payments = _payments ??= ref.read(paymentServiceProvider)();
    payments.onPaymentSuccess = (_, _) async {
      final ok = await ref
          .read(userDataProvider.notifier)
          .addToLibrary(book.id, purchased: true, price: book.price);
      if (mounted) {
        toast(context, ok ? '${book.title} is in your library.' : saveFailed);
      }
    };
    payments.onPaymentError = (_, _) {
      if (mounted) toast(context, 'Payment didn’t go through. Try again.');
    };
    try {
      await payments.openCheckout(
        userId: user.uid,
        bookId: book.id,
        bookTitle: book.title,
        amount: book.price,
        email: user.email,
      );
    } catch (_) {
      if (mounted) toast(context, 'Couldn’t open checkout. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final user = ref.watch(userDataProvider);
    final style = FilledButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: bookTint(book),
      minimumSize: const Size(200, 52),
    );
    final note = context.text.bodyMedium!.copyWith(color: Colors.white);

    if (!book.canRead) return Text('Not available to read yet.', style: note);
    if (book.isFree || user.library.contains(book.id)) {
      final p = user.progress[book.id];
      final finished = user.completed.contains(book.id);
      final started = p != null && p.fraction > 0;
      return FilledButton(
        style: style,
        onPressed: () => context.push(Routes.read(book.id)),
        child: Text(
          finished
              ? 'Read again'
              : started
              ? 'Continue · ${p.percent}%'
              : 'Start reading',
        ),
      );
    }
    if (!AppConfig.paymentsEnabled) {
      return Text('Not on sale yet.', style: note);
    }
    return FilledButton(
      style: style,
      onPressed: _buy,
      child: Text('Buy for ₹${book.price.toStringAsFixed(2)}'),
    );
  }
}

/// Offline copies for PDF books. Bundled books are always offline.
class _Download extends ConsumerStatefulWidget {
  const _Download(this.book);
  final Book book;

  @override
  ConsumerState<_Download> createState() => _DownloadState();
}

class _DownloadState extends ConsumerState<_Download> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(downloadProvider.notifier)
          .checkDownloadStatus(widget.book.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final owned =
        book.isFree ||
        ref.watch(userDataProvider.select((s) => s.library.contains(book.id)));
    if (!owned) return const SizedBox();
    final state = ref.watch(downloadProvider)[book.id];
    final notifier = ref.read(downloadProvider.notifier);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: switch (state?.status) {
        DownloadStatus.downloading => Row(
          children: [
            Expanded(child: LinearProgressIndicator(value: state!.progress)),
            const SizedBox(width: 12),
            Text('${(state.progress * 100).round()}%'),
          ],
        ),
        DownloadStatus.downloaded => OutlinedButton.icon(
          onPressed: () => notifier.deleteBook(book.id),
          icon: const Icon(LucideIcons.trash2, size: 18),
          label: const Text('Remove download'),
        ),
        _ => OutlinedButton.icon(
          onPressed: () async {
            final ok = await notifier.downloadBook(book.id, book.pdfUrl!);
            if (!ok && context.mounted) {
              toast(context, 'Download failed. Check your connection.');
            }
          },
          icon: const Icon(LucideIcons.download, size: 18),
          label: const Text('Download to read offline'),
        ),
      },
    );
  }
}

class _Contents extends ConsumerStatefulWidget {
  const _Contents(this.book);
  final Book book;

  @override
  ConsumerState<_Contents> createState() => _ContentsState();
}

class _ContentsState extends ConsumerState<_Contents> {
  static const _short = 6;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final text = ref.watch(bookTextProvider(widget.book)).value;
    final progress = ref.watch(
      userDataProvider.select((s) => s.progress[widget.book.id]),
    );
    if (text == null) return const SizedBox();
    final chapters = text.chapters;
    final shown = _all ? chapters.length : _short.clamp(0, chapters.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Contents'),
        const SizedBox(height: 8),
        for (var i = 0; i < shown; i++)
          InkWell(
            onTap: () =>
                context.push('${Routes.read(widget.book.id)}?chapter=${i + 1}'),
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: context.colors.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      chapters[i].title,
                      style: context.text.titleMedium,
                    ),
                  ),
                  if (progress?.page == i + 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Ribbon(width: 10, length: 1.7),
                    ),
                  Text(
                    // About 1,300 characters a minute.
                    '${(chapters[i].length / 1300).ceil()} min',
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        if (chapters.length > _short)
          TextButton(
            onPressed: () => setState(() => _all = !_all),
            child: Text(_all ? 'Show fewer' : 'Show all ${chapters.length}'),
          ),
      ],
    );
  }
}
