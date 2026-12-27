import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../core/router.dart';
import '../repositories/auth_repository.dart';
import '../widgets/common.dart';

String? validateEmail(String? value) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(value?.trim() ?? '')
    ? null
    : 'Enter a valid email address.';

String? validateNewPassword(String? value) =>
    (value ?? '').length >= 8 ? null : 'Use at least 8 characters.';

/// Log in and create account. On success the router moves on by itself.
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key, required this.register});
  final bool register;

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _visible = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = ref.read(authRepositoryProvider);
    final email = _email.text.trim();
    try {
      if (widget.register) {
        await auth.signUp(
          name: _name.text.trim(),
          email: email,
          password: _password.text,
        );
      } else {
        await auth.signIn(email: email, password: _password.text);
      }
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final email = _email.text.trim();
    if (validateEmail(email) != null) {
      setState(() => _error = 'Enter your email above, then tap this again.');
      return;
    }
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (mounted) toast(context, 'Reset link sent to $email.');
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final register = widget.register;
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Text(text, style: context.text.labelMedium),
    );
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.welcome),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      register ? 'Create your account' : 'Welcome back',
                      style: context.text.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    if (register) ...[
                      label('Name'),
                      TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? 'Enter the name you’d like on your reviews.'
                            : null,
                      ),
                    ],
                    label('Email'),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: validateEmail,
                    ),
                    label('Password'),
                    TextFormField(
                      controller: _password,
                      obscureText: !_visible,
                      onFieldSubmitted: (_) => _submit(),
                      autofillHints: [
                        register
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      decoration: InputDecoration(
                        helperText: register ? 'At least 8 characters' : null,
                        suffixIcon: IconButton(
                          tooltip: _visible ? 'Hide password' : 'Show password',
                          icon: Icon(
                            _visible ? LucideIcons.eyeOff : LucideIcons.eye,
                            size: 20,
                          ),
                          onPressed: () => setState(() => _visible = !_visible),
                        ),
                      ),
                      validator: register
                          ? validateNewPassword
                          : (v) => (v ?? '').isEmpty
                                ? 'Enter your password.'
                                : null,
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            _error!,
                            style: context.text.bodyMedium!.copyWith(
                              color: context.scheme.error,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(
                        _busy
                            ? 'One moment…'
                            : register
                            ? 'Create account'
                            : 'Log in',
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (!register)
                      TextButton(
                        onPressed: _reset,
                        child: const Text('Email me a reset link'),
                      ),
                    TextButton(
                      onPressed: () => context.pushReplacement(
                        register ? Routes.login : Routes.register,
                      ),
                      child: Text(
                        register
                            ? 'I already have an account'
                            : 'Create an account instead',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
