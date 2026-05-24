import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/diary_provider.dart';

class DiaryDetailPage extends ConsumerWidget {
  final String entryId;
  const DiaryDetailPage({super.key, required this.entryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entryAsync = ref.watch(diaryEntryProvider(entryId));
    return entryAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (entry) {
        if (entry == null) {
          return const Scaffold(
              body: Center(child: Text('Entry not found')));
        }
        return _DetailView(entry: entry);
      },
    );
  }
}

class _DetailView extends ConsumerWidget {
  final DiaryEntry entry;
  const _DetailView({required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final date = DateTime.tryParse(entry.createdAt) ?? DateTime.now();
    final updatedAt = DateTime.tryParse(entry.updatedAt) ?? date;
    final wasEdited = updatedAt.difference(date).inSeconds > 5;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.edit2),
            onPressed: () =>
                context.push('/home/diary/edit/${entry.id}'),
          ),
          IconButton(
            icon: Icon(LucideIcons.trash2, color: Colors.red.shade400),
            onPressed: () => _confirmDelete(context, ref),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mood + date row
            Row(
              children: [
                Text(
                  entry.mood.emoji,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.mood.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _formatDate(date),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Title
            if (entry.title.isNotEmpty) ...[
              Text(
                entry.title,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Linked book chip
            if (entry.linkedBookTitle != null) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color:
                      theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.bookOpen,
                        size: 14,
                        color: theme.colorScheme.secondary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        entry.linkedBookTitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (entry.linkedPageNumber != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        '· p.${entry.linkedPageNumber}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.secondary.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Quote block
            if (entry.quote != null && entry.quote!.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: theme.colorScheme.primary,
                      width: 3,
                    ),
                  ),
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                ),
                child: Text(
                  '"${entry.quote}"',
                  style: GoogleFonts.lato(
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Body
            Text(
              entry.body,
              style: GoogleFonts.lato(
                fontSize: 16,
                height: 1.75,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
              ),
            ),

            if (wasEdited) ...[
              const SizedBox(height: 24),
              Text(
                'Edited ${_formatDate(updatedAt)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text('This entry will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete',
                style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(diaryNotifierProvider.notifier).deleteEntry(entry.id);
      if (context.mounted) context.pop();
    }
  }

  String _formatDate(DateTime d) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[d.month]} ${d.day}, ${d.year}';
  }
}
