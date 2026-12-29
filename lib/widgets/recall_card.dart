import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_theme.dart';
import '../core/format.dart';
import '../core/router.dart';
import '../models/diary_entry.dart';
import '../models/recall.dart';

/// Invites the reader to look back on saved quotes. Takes no space when there
/// is nothing to show.
class RecallCard extends StatelessWidget {
  const RecallCard(this.entries, {super.key, this.onlyReady = false});
  final List<DiaryEntry> entries;

  /// Stay hidden until a quote's day has come.
  final bool onlyReady;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final queue = recallQueue(entries, now);
    if (queue.isEmpty) return const SizedBox.shrink();
    final first = queue.first;
    final ready = first.recallReady(now);
    if (onlyReady && !ready) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: context.scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.recall),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ready
                      ? '${count(queue.length, 'quote')} to look back on'
                      : 'Your next quote comes back '
                            '${daysAhead(first.recallOn!, now)}',
                  style: context.text.labelMedium,
                ),
                if (ready) ...[
                  const SizedBox(height: 10),
                  Text(
                    first.quote!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge!.copyWith(
                      fontWeight: FontWeight.w400,
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (ready)
                  FilledButton(
                    onPressed: () => context.push(Routes.recall),
                    child: const Text('Look back'),
                  )
                else
                  OutlinedButton(
                    onPressed: () => context.push(Routes.recall),
                    child: const Text('Practise now'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
