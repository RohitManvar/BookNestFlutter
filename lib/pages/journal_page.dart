import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../core/format.dart';
import '../core/router.dart';
import '../providers/book_provider.dart';
import '../providers/diary_provider.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/recall_card.dart';

class JournalPage extends ConsumerWidget {
  const JournalPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pad = gutter(context, max: 680);
    final entries = ref.watch(diaryProvider);
    void write() => context.push(Routes.journalNew);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, 20, pad, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Journal', style: context.text.headlineMedium),
                ),
                if (entries.value?.isNotEmpty ?? false)
                  FilledButton.icon(
                    onPressed: write,
                    icon: const Icon(LucideIcons.plus, size: 18),
                    label: const Text('New entry'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ...entries.when(
              skipLoadingOnReload: true,
              loading: () => const [
                Padding(
                  padding: EdgeInsets.all(64),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (_, _) => [
                Notice.offline(onRetry: () => ref.invalidate(diaryProvider)),
              ],
              data: (list) => list.isEmpty
                  ? [
                      Notice(
                        icon: LucideIcons.edit3,
                        title: 'Keep the lines that stay with you',
                        message:
                            'Select any passage while you read to save it here, '
                            'or write down what you thought.',
                        action: 'Write an entry',
                        onAction: write,
                      ),
                    ]
                  : [RecallCard(list), for (final e in list) _Entry(e)],
            ),
          ],
        ),
      ),
    );
  }
}

class _Entry extends ConsumerWidget {
  const _Entry(this.entry);
  final DiaryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(bookProvider(entry.linkedBookId ?? ''));
    final quote = entry.quote ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: context.scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: context.colors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.journalEntry(entry.id)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (quote.isNotEmpty) ...[
                  Text(
                    quote,
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge!.copyWith(
                      fontWeight: FontWeight.w400,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                if (entry.title.isNotEmpty) ...[
                  Text(entry.title, style: context.text.titleLarge),
                  const SizedBox(height: 4),
                ],
                if (entry.body.isNotEmpty) ...[
                  Text(
                    entry.body,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                ],
                Row(
                  children: [
                    if (book != null) ...[
                      BookCover(book, width: 26),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        [
                          if (entry.linkedBookTitle != null)
                            entry.linkedBookTitle!,
                          friendlyDate(entry.createdAt, DateTime.now()),
                        ].join(' · '),
                        style: context.text.bodySmall,
                      ),
                    ),
                    Text(
                      '${entry.mood.emoji} ${entry.mood.label}',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
