import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_theme.dart';
import '../core/format.dart';
import '../models/book.dart';
import '../providers/review_provider.dart';
import '../repositories/auth_repository.dart';
import 'common.dart';

class Stars extends StatelessWidget {
  const Stars(this.rating, {super.key, this.size = 16});
  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${rating.round()} out of 5 stars',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= rating.round()
                ? Icons.star_rounded
                : Icons.star_border_rounded,
            size: size,
            color: context.scheme.primary,
          ),
      ],
    ),
  );
}

class Reviews extends ConsumerWidget {
  const Reviews(this.book, {super.key});
  final Book book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(authStateProvider).value?.uid;
    final async = ref.watch(reviewsProvider(book.id));
    final reviews = async.value ?? const [];
    final mine = reviews.where((r) => r.userId == uid).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          'Reviews',
          trailing: async.hasValue
              ? TextButton(
                  onPressed: () => showReviewSheet(context, book, mine),
                  child: Text(
                    mine == null ? 'Write a review' : 'Edit your review',
                  ),
                )
              : null,
        ),
        const SizedBox(height: 4),
        if (async.hasError)
          Row(
            children: [
              const Expanded(child: Text('Couldn’t load reviews.')),
              TextButton(
                onPressed: () => ref.invalidate(reviewsProvider(book.id)),
                child: const Text('Try again'),
              ),
            ],
          )
        else if (async.hasValue && reviews.isEmpty)
          Text(
            'No reviews yet. Yours would be the first.',
            style: context.text.bodyMedium!.copyWith(
              color: context.colors.muted,
            ),
          ),
        for (final r in reviews)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(r.userName, style: context.text.titleSmall),
                    ),
                    Stars(r.rating),
                  ],
                ),
                Text(
                  friendlyDate(r.createdAt, DateTime.now()),
                  style: context.text.bodySmall,
                ),
                if (r.text.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(r.text, style: context.text.bodyLarge),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

Future<void> showReviewSheet(
  BuildContext context,
  Book book,
  BookReview? mine,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _ReviewSheet(book, mine),
);

class _ReviewSheet extends ConsumerStatefulWidget {
  const _ReviewSheet(this.book, this.mine);
  final Book book;
  final BookReview? mine;

  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  late final _text = TextEditingController(text: widget.mine?.text);
  late int _rating = widget.mine?.rating.round() ?? 0;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<void> Function(AppUser user) action,
    String done,
  ) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action(user);
      ref.invalidate(reviewsProvider(widget.book.id));
      if (mounted) Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      toast(context, saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(reviewRepositoryProvider);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom, //
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Review ${widget.book.title}',
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: count(i, 'star'),
                  isSelected: i == _rating,
                  onPressed: () => setState(() => _rating = i),
                  icon: Icon(
                    i <= _rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 34,
                    color: context.scheme.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            minLines: 4,
            maxLines: 8,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'What should another reader know? (optional)',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy || _rating == 0
                ? null
                : () => _run(
                    (user) => repo.submitReview(
                      bookId: widget.book.id,
                      userId: user.uid,
                      userName: user.name,
                      rating: _rating.toDouble(),
                      text: _text.text.trim(),
                    ),
                    'Review posted.',
                  ),
            child: Text(_rating == 0 ? 'Choose a rating first' : 'Post review'),
          ),
          if (widget.mine != null)
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _run(
                      (user) => repo.deleteReview(widget.book.id, user.uid),
                      'Review deleted.',
                    ),
              child: const Text('Delete review'),
            ),
        ],
      ),
    );
  }
}
