import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../core/router.dart';
import '../models/recall.dart';
import '../providers/book_provider.dart';
import '../providers/diary_provider.dart';
import '../providers/library_provider.dart';
import '../repositories/auth_repository.dart';
import '../widgets/common.dart';

/// Writes a new entry, optionally from a [draft], or edits the one with [id].
class JournalEntryPage extends ConsumerWidget {
  const JournalEntryPage({super.key, this.id, this.draft});
  final String? id;
  final DiaryEntry? draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) {
      final uid = ref.watch(authStateProvider).value?.uid ?? '';
      return _Editor(draft ?? DiaryEntry.empty(uid));
    }
    final entries = ref.watch(diaryProvider);
    final entry = entries.value?.where((e) => e.id == id).firstOrNull;
    if (entry != null) return _Editor(entry);
    return Scaffold(
      appBar: AppBar(),
      body: entries.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Notice(
              icon: LucideIcons.edit3,
              title: 'Entry not found',
              message: 'It may have been deleted.',
              action: 'Open journal',
              onAction: () => context.go(Routes.journal),
            ),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor(this.entry);
  final DiaryEntry entry;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late final _title = TextEditingController(text: widget.entry.title);
  late final _body = TextEditingController(text: widget.entry.body);
  late final _quote = TextEditingController(text: widget.entry.quote);
  late DiaryMood _mood = widget.entry.mood;
  late String? _bookId = widget.entry.linkedBookId;
  bool _busy = false;
  bool _done = false;

  bool get _isNew => widget.entry.id.isEmpty;

  /// What would be saved right now.
  DiaryEntry get _draft {
    final book = ref.read(bookProvider(_bookId ?? ''));
    final quote = _quote.text.trim();
    return widget.entry.copyWith(
      title: _title.text.trim(),
      body: _body.text.trim(),
      quote: quote.isEmpty ? null : quote,
      mood: _mood,
      linkedBookId: _bookId,
      linkedBookTitle: _bookId == widget.entry.linkedBookId
          ? widget.entry.linkedBookTitle
          : book?.title,
    );
  }

  bool get _isEmpty =>
      '${_title.text}${_body.text}${_quote.text}'.trim().isEmpty;

  bool get _dirty => !_done && !_isEmpty && (_isNew || _draft != widget.entry);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _quote.dispose();
    super.dispose();
  }

  void _close() {
    setState(() => _done = true);
    context.canPop() ? context.pop() : context.go(Routes.journal);
  }

  Future<void> _save() async {
    if (_isEmpty) {
      toast(context, 'Write something first.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(diaryProvider.notifier).save(_draft);
      if (!mounted) return;
      toast(
        context,
        _isNew && _quote.text.trim().isNotEmpty
            ? 'Saved. This quote will come back in ${Recall.steps.first} days.'
            : 'Saved to your journal.',
      );
      _close();
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      toast(context, saveFailed);
    }
  }

  Future<void> _delete() async {
    final ok = await confirm(
      context,
      title: 'Delete this entry?',
      message: 'You can’t undo this.',
      action: 'Delete entry',
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(diaryProvider.notifier).delete(widget.entry);
      if (!mounted) return;
      toast(context, 'Entry deleted.');
      _close();
    } catch (_) {
      if (mounted) toast(context, saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userDataProvider);
    final books = (ref.watch(booksProvider).value ?? const <Book>[])
        .where(
          (b) =>
              b.id == _bookId ||
              user.library.contains(b.id) ||
              user.completed.contains(b.id),
        )
        .toList();
    final pad = gutter(context, max: 640);
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Text(text, style: context.text.labelMedium),
    );

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await confirm(
          context,
          title: 'Discard changes?',
          message: 'What you wrote here hasn’t been saved.',
          action: 'Discard',
        );
        if (ok && mounted) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isNew ? 'New entry' : 'Edit entry'),
          actions: [
            if (!_isNew)
              IconButton(
                tooltip: 'Delete entry',
                onPressed: _delete,
                icon: const Icon(LucideIcons.trash2, size: 20),
              ),
            Padding(
              padding: const EdgeInsets.only(left: 4, right: 12),
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                onPressed: _busy ? null : _save,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(pad, 0, pad, 40),
          children: [
            label('Quote'),
            TextField(
              controller: _quote,
              minLines: 1,
              maxLines: 10,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              style: context.text.titleLarge!.copyWith(
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
              decoration: const InputDecoration(
                hintText: 'A line worth keeping (optional)',
              ),
            ),
            label('Title'),
            TextField(
              controller: _title,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Optional'),
            ),
            label('Your thoughts'),
            TextField(
              controller: _body,
              minLines: 5,
              maxLines: null,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
            ),
            label('How did it leave you?'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in DiaryMood.values)
                  ChoiceChip(
                    label: Text('${m.emoji} ${m.label}'),
                    selected: m == _mood,
                    onSelected: (_) => setState(() => _mood = m),
                  ),
              ],
            ),
            if (books.isNotEmpty) ...[
              label('Book'),
              DropdownButtonFormField<String?>(
                initialValue: books.any((b) => b.id == _bookId)
                    ? _bookId
                    : null,
                isExpanded: true,
                items: [
                  const DropdownMenuItem(child: Text('None')),
                  for (final b in books)
                    DropdownMenuItem(
                      value: b.id,
                      child: Text(b.title, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => _bookId = v),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
