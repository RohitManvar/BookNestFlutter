import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../core/format.dart';
import '../core/router.dart';
import '../models/recall.dart';
import '../providers/book_provider.dart';
import '../providers/diary_provider.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';

/// Shows saved quotes one at a time: recall, reveal, then say how it went.
class RecallPage extends ConsumerStatefulWidget {
  const RecallPage({super.key});

  @override
  ConsumerState<RecallPage> createState() => _RecallPageState();
}

class _RecallPageState extends ConsumerState<RecallPage> {
  /// Fixed when the page opens, so that saving an answer doesn't reorder it.
  List<DiaryEntry>? _queue;
  int _index = 0;
  bool _revealed = false;
  bool _busy = false;

  void _close() =>
      context.canPop() ? context.pop() : context.go(Routes.journal);

  Future<void> _answer(DiaryEntry before, DiaryEntry after) async {
    setState(() => _busy = true);
    try {
      if (after != before) {
        await ref.read(diaryProvider.notifier).saveRecall(after);
      }
      if (!mounted) return;
      setState(() {
        _index++;
        _revealed = false;
      });
    } catch (_) {
      if (mounted) toast(context, saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(diaryProvider);
    if (_queue == null && entries.hasValue && !entries.isLoading) {
      _queue = recallQueue(entries.requireValue, DateTime.now());
    }
    final queue = _queue;
    final entry = queue?.elementAtOrNull(_index);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close',
          onPressed: _close,
          icon: const Icon(LucideIcons.x, size: 20),
        ),
        title: Text(
          entry == null ? 'Look back' : '${_index + 1} of ${queue!.length}',
        ),
        actions: [
          if (entry != null)
            PopupMenuButton<void>(
              tooltip: 'More',
              enabled: !_busy,
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: () => _answer(entry, entry.recallStopped()),
                  child: const Text('Stop showing this quote'),
                ),
              ],
            ),
        ],
      ),
      body: switch ((queue, entry)) {
        (null, _) when entries.hasError && !entries.isLoading => Notice.offline(
          onRetry: () => ref.invalidate(diaryProvider),
        ),
        (null, _) => const Center(child: CircularProgressIndicator()),
        ([], _) => Notice(
          icon: LucideIcons.edit3,
          title: 'No quotes to look back on',
          message:
              'Select a passage while you read to save it. It will come '
              'back here after a couple of days.',
          action: 'Open journal',
          onAction: () => context.go(Routes.journal),
        ),
        (_, null) => Notice(
          icon: LucideIcons.check,
          title: 'All done',
          message: 'You looked back on ${count(queue!.length, 'quote')}.',
          action: 'Done',
          onAction: _close,
        ),
        (_, final e?) => _card(context, e),
      },
    );
  }

  Widget _card(BuildContext context, DiaryEntry entry) {
    final pad = gutter(context, max: 600);
    final book = ref.watch(bookProvider(entry.linkedBookId ?? ''));
    final title = entry.linkedBookTitle ?? book?.title;
    final note = [
      entry.title,
      entry.body,
    ].where((s) => s.isNotEmpty).join('\n');
    final hidden = title != null || note.isNotEmpty;
    final open = _revealed || !hidden;
    final now = DateTime.now();

    return ListView(
      key: ValueKey(entry.id),
      padding: EdgeInsets.fromLTRB(pad, 28, pad, 40),
      children: [
        Text(
          entry.quote!,
          style: context.text.headlineSmall!.copyWith(
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        if (!open) ...[
          Text(
            title != null
                ? 'Which book is this from, and why did you keep it?'
                : 'Why did you keep this?',
            style: context.text.bodyLarge!.copyWith(
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => setState(() => _revealed = true),
            child: const Text('Reveal'),
          ),
        ] else ...[
          if (title != null) ...[
            Row(
              children: [
                if (book != null) ...[
                  BookCover(book, width: 48),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.text.titleLarge),
                      if (book != null)
                        Text(book.author, style: context.text.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
          if (note.isNotEmpty) ...[
            Text('What you wrote', style: context.text.labelMedium),
            const SizedBox(height: 6),
            Text(note, style: context.text.bodyLarge),
            const SizedBox(height: 20),
          ],
          Text(
            'Saved ${friendlyDate(entry.createdAt, now)}',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(
                onPressed: _busy
                    ? null
                    : () => _answer(entry, entry.remembered(now)),
                child: const Text('I remembered'),
              ),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _answer(entry, entry.forgotten(now)),
                child: const Text('Show me tomorrow'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
