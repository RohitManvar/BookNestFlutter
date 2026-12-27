import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_theme.dart';
import '../auth/auth_page.dart';
import '../auth/onboarding_page.dart';
import '../core/app_config.dart';
import '../core/format.dart';
import '../core/router.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../services/notification_service.dart';
import '../widgets/common.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    if (user == null) return const Scaffold();
    final demo = ref.watch(demoModeProvider);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final auth = ref.read(authRepositoryProvider);
    final width = MediaQuery.sizeOf(context).width;
    final pad = width > 680 ? (width - 640) / 2 : 20.0;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 36, bottom: 8),
      child: Text(text, style: context.text.titleLarge),
    );

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.home),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(pad, 4, pad, 48),
        children: [
          Text(user.name, style: context.text.headlineMedium),
          const SizedBox(height: 2),
          Text(
            user.email ?? 'Your reading is stored on this device only.',
            style: context.text.bodyMedium!.copyWith(
              color: context.colors.muted,
            ),
          ),
          if (!user.emailVerified)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => _try(
                  context,
                  auth.sendEmailVerification,
                  'Verification email sent.',
                ),
                child: const Text('Verify your email'),
              ),
            ),
          const SizedBox(height: 24),
          const _Stats(),

          heading('Reading'),
          Text('Daily goal', style: context.text.labelMedium),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              for (final g in dailyGoals)
                ButtonSegment(value: g, label: Text('$g min')),
            ],
            selected: {settings.dailyGoal},
            onSelectionChanged: (s) =>
                notifier.update((v) => v.copyWith(dailyGoal: s.first)),
          ),
          const SizedBox(height: 20),
          Text('Appearance', style: context.text.labelMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) =>
                notifier.update((v) => v.copyWith(themeMode: s.first)),
          ),

          heading('Account'),
          _row(
            context,
            LucideIcons.user,
            'Change name',
            () => _form(
              context,
              title: 'Change name',
              action: 'Save name',
              fields: [_Field('Name', initial: user.name)],
              done: 'Name changed.',
              submit: (v) => auth.updateName(v[0].trim()),
            ),
          ),
          if (!demo) ...[
            _row(
              context,
              LucideIcons.mail,
              'Change email',
              () => _form(
                context,
                title: 'Change email',
                action: 'Send confirmation',
                fields: const [
                  _Field('New email', validator: validateEmail),
                  _Field('Password', secret: true),
                ],
                done: 'Open the link we sent to your new email to confirm it.',
                submit: (v) =>
                    auth.updateEmail(email: v[0].trim(), password: v[1]),
              ),
            ),
            _row(
              context,
              LucideIcons.lock,
              'Change password',
              () => _form(
                context,
                title: 'Change password',
                action: 'Save password',
                fields: const [
                  _Field('Current password', secret: true),
                  _Field(
                    'New password',
                    secret: true,
                    validator: validateNewPassword,
                  ),
                ],
                done: 'Password changed.',
                submit: (v) => auth.updatePassword(current: v[0], next: v[1]),
              ),
            ),
          ],
          _row(
            context,
            LucideIcons.fileText,
            'Licences',
            () => showLicensePage(
              context: context,
              applicationName: AppConfig.appName,
              applicationVersion: AppConfig.version,
            ),
          ),
          if (demo)
            _row(context, LucideIcons.trash2, 'Reset demo', () async {
              final ok = await confirm(
                context,
                title: 'Reset the demo?',
                message:
                    'This clears your shelves, journal and reading history '
                    'from this device.',
                action: 'Reset demo',
              );
              if (!ok) return;
              await ref.read(userRepositoryProvider).deleteAllData(user.uid);
              await auth.signOut();
            }, danger: true)
          else ...[
            _row(context, LucideIcons.logOut, 'Log out', () async {
              if (!kIsWeb) {
                // Stop this device receiving the reader's notifications.
                try {
                  await ref
                      .read(notificationServiceProvider)
                      .removeTokenForUser(user.uid);
                } catch (_) {}
              }
              await auth.signOut();
            }),
            _row(
              context,
              LucideIcons.trash2,
              'Delete account',
              () => _form(
                context,
                title: 'Delete account?',
                message:
                    'This permanently deletes your shelves, journal, reviews '
                    'and reading history.',
                action: 'Delete account',
                fields: const [_Field('Password', secret: true)],
                done: 'Account deleted.',
                submit: (v) async {
                  // Checked first, so a wrong password deletes nothing.
                  await auth.reauthenticate(v[0]);
                  await ref
                      .read(userRepositoryProvider)
                      .deleteAllData(user.uid);
                  await auth.deleteAccount();
                },
              ),
              danger: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool danger = false,
  }) {
    final color = danger ? context.scheme.error : context.scheme.onSurface;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 20, color: color),
      title: Text(label, style: context.text.bodyLarge!.copyWith(color: color)),
      onTap: onTap,
    );
  }

  Future<void> _try(
    BuildContext context,
    Future<void> Function() action,
    String done,
  ) async {
    try {
      await action();
      if (context.mounted) toast(context, done);
    } on AuthFailure catch (e) {
      if (context.mounted) toast(context, e.message);
    }
  }

  Future<void> _form(
    BuildContext context, {
    required String title,
    required String action,
    required List<_Field> fields,
    required String done,
    required Future<void> Function(List<String>) submit,
    String? message,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => _FormDialog(title, message, action, fields, submit),
    );
    if (ok ?? false) messenger.showSnackBar(SnackBar(content: Text(done)));
  }
}

class _Field {
  const _Field(this.label, {this.initial, this.secret = false, this.validator});
  final String label;
  final String? initial;
  final bool secret;
  final String? Function(String?)? validator;
}

class _FormDialog extends StatefulWidget {
  const _FormDialog(
    this.title,
    this.message,
    this.action,
    this.fields,
    this.submit,
  );
  final String title;
  final String? message;
  final String action;
  final List<_Field> fields;
  final Future<void> Function(List<String>) submit;

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  final _form = GlobalKey<FormState>();
  late final _controllers = [
    for (final f in widget.fields) TextEditingController(text: f.initial),
  ];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await widget.submit([for (final c in _controllers) c.text]);
    } on AuthFailure catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    }
    if (!mounted) return;
    if (error == null) return Navigator.pop(context, true);
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 360,
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.message != null) Text(widget.message!),
              for (final (i, f) in widget.fields.indexed) ...[
                const SizedBox(height: 14),
                Text(f.label, style: context.text.labelMedium),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _controllers[i],
                  obscureText: f.secret,
                  autofocus: i == 0,
                  onFieldSubmitted: (_) => _submit(),
                  validator:
                      f.validator ??
                      (v) =>
                          (v ?? '').trim().isEmpty ? 'This is required.' : null,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: context.scheme.error)),
              ],
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context, false),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _busy ? null : _submit,
        child: Text(_busy ? 'One moment…' : widget.action),
      ),
    ],
  );
}

/// This week's minutes per day, with lifetime totals above.
class _Stats extends ConsumerWidget {
  const _Stats();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userDataProvider);
    final now = DateTime.now();
    final days = [
      for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
    ];
    final minutes = [for (final d in days) user.minutesOn(d)];
    final top = minutes.reduce((a, b) => a > b ? a : b);
    final total = user.readingTime.values.fold(0, (a, b) => a + b) ~/ 60;
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    Widget figure(String value, String label, {int flex = 2}) => Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: context.text.headlineSmall),
          ),
          Text(label, style: context.text.bodySmall),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              figure(duration(total), 'time read', flex: 3),
              figure(count(user.streak, 'day'), 'streak'),
              figure('${user.completed.length}', 'finished'),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            top == 0
                ? 'Minutes per day will show here once you start reading.'
                : 'Minutes per day, last 7 days',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, d) in days.indexed)
                  Expanded(
                    child: Semantics(
                      label: '${names[d.weekday - 1]}: ${minutes[i]} minutes',
                      excludeSemantics: true,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (minutes[i] > 0)
                            Text(
                              '${minutes[i]}',
                              style: context.text.labelSmall,
                            ),
                          const SizedBox(height: 4),
                          Container(
                            width: 24,
                            height: top == 0 ? 2 : 2 + 70 * minutes[i] / top,
                            decoration: BoxDecoration(
                              color: minutes[i] > 0
                                  ? context.scheme.primary
                                  : context.colors.line,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            names[d.weekday - 1],
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
