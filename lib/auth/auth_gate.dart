import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:booknest/auth/login.dart';
import 'package:booknest/pages/home.dart';
import 'package:booknest/pages/onboarding.dart';
import '../repositories/auth_repository.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user != null) return const _OnboardingCheck();
        return const LoginScreen();
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      ),
      error: (e, trace) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _OnboardingCheck extends StatefulWidget {
  const _OnboardingCheck();

  @override
  State<_OnboardingCheck> createState() => _OnboardingCheckState();
}

class _OnboardingCheckState extends State<_OnboardingCheck> {
  bool? _onboardingDone;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final done = await isOnboardingComplete();
    if (mounted) setState(() => _onboardingDone = done);
  }

  @override
  Widget build(BuildContext context) {
    if (_onboardingDone == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_onboardingDone!) {
      return const HomePage();
    }
    return const OnboardingPage();
  }
}
