import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_theme.dart';
import '../providers/book_provider.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';

const dailyGoals = [5, 15, 30, 60];

/// One screen: genres shape the first recommendations, the goal drives the
/// progress shown on Home. Both can be left as they are.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _genres = <String>{};
  int _goal = 15;

  void _finish() {
    if (_genres.isNotEmpty) {
      ref.read(userDataProvider.notifier).setGenres(_genres.toList());
    }
    ref
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(dailyGoal: _goal, onboarded: true));
  }

  @override
  Widget build(BuildContext context) {
    final books = ref.watch(booksProvider).value ?? const <Book>[];
    final genres = {for (final b in books) b.category}.toList()..sort();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (genres.isNotEmpty) ...[
                    Text(
                      'What do you like to read?',
                      style: context.text.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pick any that appeal. We’ll suggest a first book.',
                      style: context.text.bodyMedium!.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 10,
                      children: [
                        for (final g in genres)
                          FilterChip(
                            label: Text(g),
                            selected: _genres.contains(g),
                            onSelected: (on) => setState(
                              () => on ? _genres.add(g) : _genres.remove(g),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                  Text(
                    'How long would you like to read each day?',
                    style: context.text.headlineSmall,
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: [
                        for (final g in dailyGoals)
                          ButtonSegment(value: g, label: Text('$g min')),
                      ],
                      selected: {_goal},
                      onSelectionChanged: (s) =>
                          setState(() => _goal = s.first),
                    ),
                  ),
                  const SizedBox(height: 44),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _finish,
                      child: const Text('Choose a book'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
