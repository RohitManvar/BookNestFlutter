import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../core/router.dart';
import '../repositories/auth_repository.dart';
import '../widgets/book_cover.dart';

const _tabs = [
  (LucideIcons.home, 'Home'),
  (LucideIcons.search, 'Discover'),
  (LucideIcons.library, 'Library'),
  (LucideIcons.edit3, 'Journal'),
];

/// Bottom tabs on phones, a labelled sidebar on wide screens.
class AppShell extends StatelessWidget {
  const AppShell(this.shell, {super.key});
  final StatefulNavigationShell shell;

  void _go(int i) {
    HapticFeedback.selectionClick();
    shell.goBranch(i, initialLocation: i == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    if (context.isWide) {
      return Scaffold(
        body: Row(
          children: [
            _Sidebar(index: shell.currentIndex, onTap: _go),
            Expanded(child: shell),
          ],
        ),
      );
    }
    return Scaffold(
      // Pages scroll under the frosted bar.
      extendBody: true,
      body: shell,
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: _go,
            destinations: [
              for (final (icon, label) in _tabs)
                NavigationDestination(icon: Icon(icon), label: label),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(authStateProvider).value?.name ?? '';
    return Container(
      width: 220,
      color: context.scheme.surfaceContainerLowest,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 12, bottom: 28),
            child: Wordmark(),
          ),
          for (final (i, (icon, label)) in _tabs.indexed)
            _item(context, icon, label, () => onTap(i), selected: i == index),
          const Spacer(),
          _item(
            context,
            LucideIcons.user,
            name,
            () => context.push(Routes.profile),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool selected = false,
  }) {
    final color = selected
        ? context.scheme.onPrimaryContainer
        : context.colors.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected
              ? context.scheme.primaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelLarge!.copyWith(color: color),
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

/// "BookNest" with a ribbon hanging from the top of the screen.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.color, this.size = 22});
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Ribbon(width: size * .55, length: 3.9),
      SizedBox(width: size * .45),
      Text(
        'BookNest',
        style: context.text.titleLarge!.copyWith(
          fontSize: size,
          height: 1.1,
          color: color,
        ),
      ),
    ],
  );
}
