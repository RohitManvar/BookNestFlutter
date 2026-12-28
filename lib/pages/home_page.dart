import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../core/format.dart';
import '../core/router.dart';
import '../providers/book_provider.dart';
import '../providers/diary_provider.dart';
import '../providers/library_provider.dart';
import '../providers/recommendation_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/recall_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pad = gutter(context);
    final books = ref.watch(booksProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: books.when(
          skipLoadingOnReload: true,
          loading: () => const _HomeSkeleton(),
          error: (_, _) =>
              Notice.offline(onRetry: () => ref.invalidate(booksProvider)),
          data: (all) => RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(diaryProvider);
              await ref.read(userDataProvider.notifier).refresh();
              return ref.refresh(booksProvider.future).then((_) {});
            },
            child: ListView(
              padding: EdgeInsets.only(top: 20, bottom: pageEnd(context)),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: pad),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          greeting(DateTime.now()),
                          style: context.text.headlineMedium,
                        ),
                      ),
                      if (!context.isWide)
                        IconButton.filledTonal(
                          tooltip: 'Profile',
                          style: IconButton.styleFrom(
                            backgroundColor:
                                context.scheme.surfaceContainerHighest,
                            foregroundColor: context.scheme.onSurface,
                          ),
                          onPressed: () => context.push(Routes.profile),
                          icon: const Icon(LucideIcons.user, size: 20),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (all.isEmpty)
                  const Notice(
                    icon: LucideIcons.bookOpen,
                    title: 'No books yet',
                    message: 'New books will show up here once they’re added.',
                  )
                else
                  ..._content(context, ref, all, pad),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    List<Book> all,
    double pad,
  ) {
    final user = ref.watch(userDataProvider);
    final picks = ref.watch(recommendationProvider);
    final byId = {for (final b in all) b.id: b};
    final reading = [
      for (final id in user.reading)
        if (byId[id] != null) byId[id]!,
    ];
    final current = reading.firstOrNull;
    final featured = current ?? picks.books.firstOrNull ?? all.first;
    final short = all.where((b) => b.minutes > 0 && b.minutes <= 150).toList()
      ..sort((a, b) => a.minutes.compareTo(b.minutes));
    final hero = _Hero(
      book: featured,
      progress: current == null ? null : user.progress[featured.id],
    );
    final suggestions = picks.books.where((b) => b.id != featured.id).toList();

    return [
      Padding(
        padding: EdgeInsets.symmetric(horizontal: pad),
        child: context.isWide
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 5, child: hero),
                    const SizedBox(width: 20),
                    const Expanded(flex: 3, child: _Goal()),
                  ],
                ),
              )
            : Column(
                children: [hero, const SizedBox(height: 14), const _Goal()],
              ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(pad, 14, pad, 0),
        child: RecallCard(
          ref.watch(diaryProvider).value ?? const [],
          onlyReady: true,
        ),
      ),
      const SizedBox(height: 22),
      if (reading.length > 1) ...[
        Shelf(
          title: 'Also reading',
          books: reading.skip(1).toList(),
          caption: (b) => '${user.progress[b.id]?.percent ?? 0}% read',
        ),
        const SizedBox(height: 16),
      ],
      if (suggestions.isNotEmpty) ...[
        Shelf(
          title: picks.reason,
          books: suggestions,
          caption: (b) => b.category,
        ),
        const SizedBox(height: 16),
      ],
      if (short.isNotEmpty)
        Shelf(
          title: 'Finish one this weekend',
          books: short,
          caption: (b) => duration(b.minutes),
        ),
    ];
  }
}

/// The book in progress, or a suggested first one, on its own colour.
class _Hero extends StatelessWidget {
  const _Hero({required this.book, this.progress});
  final Book book;
  final ReadingProgress? progress;

  @override
  Widget build(BuildContext context) {
    final tint = bookTint(book);
    final p = progress;
    final wide = context.isWide;
    final soft = Colors.white.withValues(alpha: .84);
    final left = (book.minutes * (1 - (p?.fraction ?? 0))).ceil();
    const tag = 'home-hero';
    final cover = BookCover(book, width: wide ? 190 : 176, tag: tag);
    final details = Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          p == null ? 'A good first read' : 'Continue reading',
          style: context.text.labelMedium!.copyWith(color: soft),
        ),
        // On a phone the cover is large enough to name the book itself.
        if (wide) ...[
          const SizedBox(height: 8),
          Text(
            book.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.text.headlineMedium!.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            book.author,
            style: context.text.bodyLarge!.copyWith(color: soft),
          ),
        ],
        const SizedBox(height: 14),
        if (p != null) ...[
          SizedBox(
            width: wide ? 320 : 176,
            child: LinearProgressIndicator(
              value: p.fraction,
              borderRadius: BorderRadius.circular(2),
              color: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: .28),
              semanticsLabel: 'Reading progress',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            left > 0
                ? '${p.percent}% · ${duration(left)} left'
                : '${p.percent}% read',
            style: context.text.bodySmall!.copyWith(color: soft),
          ),
          const SizedBox(height: 18),
        ] else if (wide && book.description != null) ...[
          Text(
            book.description!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium!.copyWith(color: soft),
          ),
          const SizedBox(height: 18),
        ],
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: tint,
            minimumSize: const Size(176, 48),
          ),
          onPressed: () => p == null
              ? context.push(Routes.book(book.id), extra: tag)
              : context.push(Routes.read(book.id)),
          child: Text(p == null ? 'See the book' : 'Continue'),
        ),
      ],
    );
    return Pressable(
      onTap: () => context.push(Routes.book(book.id), extra: tag),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned.fill(child: CoverGlow(book)),
            Padding(
              padding: EdgeInsets.all(wide ? 32 : 28),
              child: wide
                  ? Row(
                      children: [
                        cover,
                        const SizedBox(width: 36),
                        Expanded(child: details),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: Column(
                        children: [cover, const SizedBox(height: 24), details],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Today's minutes against the goal, and which days this week had reading.
class _Goal extends ConsumerWidget {
  const _Goal();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userDataProvider);
    final goal = ref.watch(settingsProvider.select((s) => s.dailyGoal));
    final now = DateTime.now();
    final today = user.minutesOn(now);
    final streak = user.streak;
    final ring = SizedBox.square(
      dimension: 68,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder(
            tween: Tween(end: (today / goal).clamp(0, 1).toDouble()),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, value, _) => CircularProgressIndicator(
              value: value,
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              backgroundColor: context.scheme.surfaceContainerHighest,
              semanticsLabel: 'Today’s reading goal',
            ),
          ),
          Center(
            child: today >= goal
                ? Icon(LucideIcons.check, color: context.scheme.primary)
                : Text(
                    '$today',
                    textScaler: TextScaler.noScaling,
                    style: context.text.titleLarge,
                  ),
          ),
        ],
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          today >= goal ? 'Goal reached' : '${goal - today} min to go today',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: 2),
        Text(
          streak == 0
              ? 'Read today to start a streak'
              : '${count(streak, 'day')} in a row',
          style: context.text.bodySmall,
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              ring,
              const SizedBox(width: 18),
              Expanded(child: words),
            ],
          ),
          // Phones have the week on the profile page.
          if (context.isWide) ...[
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 6; i >= 0; i--)
                  _day(
                    context,
                    user,
                    DateTime(now.year, now.month, now.day - i),
                    i == 0,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _day(
    BuildContext context,
    UserDataState user,
    DateTime day,
    bool today,
  ) {
    final read = (user.readingTime[dayKey(day)] ?? 0) > 0;
    const names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Semantics(
      label: '${dayKey(day)}: ${read ? 'read' : 'no reading'}',
      excludeSemantics: true,
      child: Column(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: read ? context.scheme.primary : null,
              border: read
                  ? null
                  : Border.all(
                      color: today
                          ? context.scheme.primary
                          : context.colors.line,
                      width: today ? 2 : 1,
                    ),
            ),
            child: read
                ? Icon(
                    LucideIcons.check,
                    size: 14,
                    color: context.scheme.onPrimary,
                  )
                : null,
          ),
          const SizedBox(height: 6),
          Text(names[day.weekday - 1], style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    final pad = gutter(context);
    Widget block(double height, [double? width]) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
    );
    return Semantics(
      label: 'Loading books',
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: pad, vertical: 24),
        children: [
          Align(alignment: Alignment.centerLeft, child: block(32, 200)),
          const SizedBox(height: 24),
          block(210),
          const SizedBox(height: 14),
          block(140),
        ],
      ),
    );
  }
}
