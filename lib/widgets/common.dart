import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../core/router.dart';
import '../models/book.dart';
import '../providers/library_provider.dart';
import 'book_cover.dart';

void toast(BuildContext context, String message, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), action: action, persist: false),
    );
}

const saveFailed = 'Couldn’t save that. Check your connection and try again.';

/// Side padding that centres content in a readable column on wide screens.
double gutter(BuildContext context, {double max = 1040}) {
  final width = MediaQuery.sizeOf(context).width - (context.isWide ? 220 : 0);
  final base = context.isWide ? 40.0 : 20.0;
  return width > max + base * 2 ? (width - max) / 2 : base;
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: context.text.headlineSmall),
        ),
      ),
      ?trailing,
    ],
  );
}

/// An empty, error or missing state that says what to do next.
class Notice extends StatelessWidget {
  const Notice({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.onAction,
  });

  const Notice.offline({super.key, required VoidCallback onRetry})
    : icon = LucideIcons.wifiOff,
      title = 'Couldn’t load this',
      message = 'Check your connection, then try again.',
      action = 'Try again',
      onAction = onRetry;

  final IconData icon;
  final String title;
  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: context.colors.muted),
            const SizedBox(height: 16),
            Text(
              title,
              style: context.text.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium!.copyWith(
                color: context.colors.muted,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(action!)),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Height a [BookTile] caption takes at the reader's text size.
double captionHeight(BuildContext context) =>
    12 + MediaQuery.textScalerOf(context).scale(13) * 1.5;

/// A cover that opens the book, with an optional caption underneath.
class BookTile extends ConsumerWidget {
  const BookTile(this.book, {super.key, required this.width, this.caption});
  final Book book;
  final double width;
  final String? caption;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(
      userDataProvider.select((s) => s.favorites.contains(book.id)),
    );
    return SizedBox(
      width: width,
      child: _Lift(
        onTap: () => context.push(Routes.book(book.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(book, width: width, saved: saved),
            if (caption != null) ...[
              const SizedBox(height: 10),
              Text(
                caption!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Raises its child slightly on hover and focus.
class _Lift extends StatefulWidget {
  const _Lift({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Lift> createState() => _LiftState();
}

class _LiftState extends State<_Lift> {
  bool _raised = false;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return InkWell(
      onTap: widget.onTap,
      onHover: (v) => setState(() => _raised = v),
      onFocusChange: (v) => setState(() => _raised = v),
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: AnimatedSlide(
        offset: Offset(0, _raised && !still ? -.015 : 0),
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// A titled, horizontally scrolling row of covers.
class Shelf extends StatelessWidget {
  const Shelf({
    super.key,
    required this.title,
    required this.books,
    this.caption,
  });
  final String title;
  final List<Book> books;
  final String Function(Book)? caption;

  @override
  Widget build(BuildContext context) {
    final pad = gutter(context);
    final width = context.isWide ? 150.0 : 124.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          child: SectionTitle(title),
        ),
        SizedBox(
          height: width * 1.5 + 40 + captionHeight(context),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            // Vertical room keeps cover shadows from being clipped.
            padding: EdgeInsets.fromLTRB(pad, 16, pad, 24),
            itemCount: books.length,
            separatorBuilder: (_, _) => const SizedBox(width: 18),
            itemBuilder: (_, i) => BookTile(
              books[i],
              width: width,
              caption: caption?.call(books[i]),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shows a yes/no question. The confirm label names the action.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.scheme.error,
              foregroundColor: context.scheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
