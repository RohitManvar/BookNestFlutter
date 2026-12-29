import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app_theme.dart';
import '../core/app_config.dart';
import '../core/router.dart';
import '../pages/shell.dart';
import '../repositories/auth_repository.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  static const _art = 'assets/covers/frank.jpg';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = context.isWide;
    final buttonWidth = wide ? 280.0 : double.infinity;
    final copy = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Read the books you always meant to.',
          style: context.text.displaySmall!.copyWith(fontSize: wide ? 48 : 33),
        ),
        const SizedBox(height: 14),
        Text(
          'Unabridged classics, a quiet page to read them on, and a journal '
          'for the lines you want to keep.',
          style: context.text.bodyLarge!.copyWith(color: context.colors.muted),
        ),
        const SizedBox(height: 28),
        if (ref.watch(demoModeProvider)) ...[
          SizedBox(
            width: buttonWidth,
            child: FilledButton(
              onPressed: () => ref
                  .read(authRepositoryProvider)
                  .signIn(email: '', password: ''),
              child: const Text('Start reading'),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'No account needed. Your reading stays on this device.',
            style: context.text.bodySmall,
          ),
        ] else ...[
          SizedBox(
            width: buttonWidth,
            child: FilledButton(
              onPressed: () => context.push(Routes.register),
              child: const Text('Create an account'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: buttonWidth,
            child: OutlinedButton(
              onPressed: () => context.push(Routes.login),
              child: const Text('Log in'),
            ),
          ),
        ],
      ],
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 72),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Wordmark(size: 26),
                    const Spacer(),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: copy,
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Image.asset(
                _art,
                height: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  _art,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                Positioned(
                  left: 24,
                  top: MediaQuery.paddingOf(context).top,
                  child: const Wordmark(size: 24, color: Color(0xFF17201C)),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: copy,
            ),
          ),
        ],
      ),
    );
  }
}
