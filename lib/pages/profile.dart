import 'package:booknest/auth/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../repositories/auth_repository.dart';
import '../providers/theme_provider.dart';
import 'stats_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authStateProvider);
    final user = userAsync.value;
    final authRepo = ref.read(authRepositoryProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Profile Settings", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // USER INFO CARD
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))
              ]
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(context).primaryColor,
                    child: Text(
                      _getInitials(user),
                      style: const TextStyle(fontSize: 36, color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.displayName ?? "User",
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    user?.email ?? "No Email",
                    style: TextStyle(fontSize: 15, color: Colors.grey[400]),
                  ),
                  if (user?.emailVerified == false) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.orange.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.alertTriangle, size: 16, color: Colors.orange[400]),
                          const SizedBox(width: 8),
                          Text("Email not verified", style: TextStyle(fontSize: 12, color: Colors.orange[400], fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Account Settings Section
          _buildSectionHeader("Account Settings"),
          const SizedBox(height: 12),

          SettingTile(
            title: "Update Username",
            subtitle: user?.displayName ?? "Not set",
            icon: LucideIcons.user,
            onTap: () => _updateUsernameDialog(context, ref, authRepo, user),
          ),

          SettingTile(
            title: "Update Email",
            subtitle: user?.email ?? "No email",
            icon: LucideIcons.mail,
            onTap: () => _updateEmailDialog(context, user),
          ),

          SettingTile(
            title: "Change Password",
            subtitle: "••••••••",
            icon: LucideIcons.lock,
            onTap: () => _changePasswordDialog(context, authRepo, user),
          ),

          if (user?.emailVerified == false)
            SettingTile(
              title: "Verify Email",
              subtitle: "Send verification email",
              icon: LucideIcons.mailCheck,
              onTap: () => _sendEmailVerification(context, user),
            ),

          const SizedBox(height: 32),

          // App Settings Section
          _buildSectionHeader("App Settings"),
          const SizedBox(height: 12),

          SettingTile(
            title: "Appearance",
            subtitle: _getThemeLabel(ref.watch(themeProvider)),
            icon: LucideIcons.palette,
            onTap: () => _showThemeDialog(context, ref),
          ),

          SettingTile(
            title: "Reading Stats",
            subtitle: "Track your reading journey",
            icon: LucideIcons.barChart3,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsPage())),
          ),

          SettingTile(
            title: "About BookNest",
            subtitle: "Version 2.0.0",
            icon: LucideIcons.info,
            onTap: () => _showAbout(context),
          ),

          const SizedBox(height: 32),

          // Danger Zone
          _buildSectionHeader("Danger Zone"),
          const SizedBox(height: 12),

          SettingTile(
            title: "Delete Account",
            subtitle: "Permanently delete your account",
            icon: LucideIcons.userX,
            iconColor: Colors.red[400],
            textColor: Colors.red[400],
            onTap: () => _deleteAccountDialog(context, authRepo, user),
          ),

          const SizedBox(height: 40),

          // Logout Button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Theme.of(context).colorScheme.surface,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.white.withOpacity(0.1))
              ),
            ),
            icon: const Icon(LucideIcons.logOut),
            label: const Text("Logout", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            onPressed: () => _logout(context, authRepo),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _getInitials(User? user) {
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      final names = user.displayName!.split(' ');
      if (names.length >= 2) {
        return '${names[0][0]}${names[1][0]}'.toUpperCase();
      }
      return user.displayName![0].toUpperCase();
    }
    return user?.email?[0].toUpperCase() ?? "?";
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  void _updateUsernameDialog(BuildContext context, WidgetRef ref, AuthRepository authRepo, User? user) {
    final controller = TextEditingController(text: user?.displayName ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text("Update Username", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: "New Username",
            labelStyle: TextStyle(color: Colors.grey[400]),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey[700]!)),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).primaryColor)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel", style: TextStyle(color: Colors.grey[400]))),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isEmpty) {
                _showSnackBar(context, "Username cannot be empty");
                return;
              }

              try {
                await authRepo.updateUsername(username: newName);
                if (context.mounted) {
                  Navigator.pop(context);
                  _showSnackBar(context, "Username updated successfully!");
                }
              } catch (e) {
                if (context.mounted) {
                  _showSnackBar(context, "Error: ${e.toString()}");
                }
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  void _updateEmailDialog(BuildContext context, User? user) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text("Update Email", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "New Email",
                labelStyle: TextStyle(color: Colors.grey[400]),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey[700]!)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).primaryColor)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Current Password",
                labelStyle: TextStyle(color: Colors.grey[400]),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey[700]!)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).primaryColor)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel", style: TextStyle(color: Colors.grey[400]))),
          ElevatedButton(
            onPressed: () async {
              final newEmail = emailController.text.trim();
              final password = passwordController.text;

              if (newEmail.isEmpty || password.isEmpty) {
                _showSnackBar(context, "All fields are required");
                return;
              }

              try {
                final credential = EmailAuthProvider.credential(email: user!.email!, password: password);
                await user.reauthenticateWithCredential(credential);
                await user.verifyBeforeUpdateEmail(newEmail);

                if (context.mounted) {
                  Navigator.pop(context);
                  _showSnackBar(context, "Verification email sent to $newEmail. Please verify to complete the update.");
                }
              } on FirebaseAuthException catch (e) {
                if (context.mounted) _showSnackBar(context, _getAuthErrorMessage(e.code));
              } catch (e) {
                if (context.mounted) _showSnackBar(context, "Error: ${e.toString()}");
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  void _changePasswordDialog(BuildContext context, AuthRepository authRepo, User? user) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text("Change Password", style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPasswordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Current Password",
                  labelStyle: TextStyle(color: Colors.grey[400]),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey[700]!)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).primaryColor)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "New Password",
                  labelStyle: TextStyle(color: Colors.grey[400]),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey[700]!)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).primaryColor)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Confirm New Password",
                  labelStyle: TextStyle(color: Colors.grey[400]),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey[700]!)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).primaryColor)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel", style: TextStyle(color: Colors.grey[400]))),
          ElevatedButton(
            onPressed: () async {
              final currentPassword = currentPasswordController.text;
              final newPassword = newPasswordController.text;
              final confirmPassword = confirmPasswordController.text;

              if (currentPassword.isEmpty || newPassword.isEmpty) {
                _showSnackBar(context, "All fields are required");
                return;
              }

              if (newPassword.length < 6) {
                _showSnackBar(context, "Password must be at least 6 characters");
                return;
              }

              if (newPassword != confirmPassword) {
                _showSnackBar(context, "Passwords don't match");
                return;
              }

              try {
                await authRepo.resetPasswordFromCurrentPassword(currentPassword: currentPassword, newPassword: newPassword, email: user!.email!);

                if (context.mounted) {
                  Navigator.pop(context);
                  _showSnackBar(context, "Password updated successfully!");
                }
              } on FirebaseAuthException catch (e) {
                if (context.mounted) _showSnackBar(context, _getAuthErrorMessage(e.code));
              } catch (e) {
                if (context.mounted) _showSnackBar(context, "Error: ${e.toString()}");
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  void _deleteAccountDialog(BuildContext context, AuthRepository authRepo, User? user) {
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text("Delete Account", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("This action cannot be undone. All your data will be permanently deleted.", style: TextStyle(color: Colors.grey[400])),
            const SizedBox(height: 24),
            TextField(
              controller: passwordController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Confirm Password",
                labelStyle: TextStyle(color: Colors.grey[400]),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey[700]!)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.red)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text("Cancel", style: TextStyle(color: Colors.grey[400]))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[800]),
            onPressed: () async {
              final password = passwordController.text;

              if (password.isEmpty) {
                _showSnackBar(dialogContext, "Password is required");
                return;
              }

              try {
                await authRepo.deleteAccount(email: user!.email!, password: password);

                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
              } on FirebaseAuthException catch (e) {
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  _showSnackBar(context, _getAuthErrorMessage(e.code));
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  _showSnackBar(context, "Error: ${e.toString()}");
                }
              }
            },
            child: const Text("Delete My Account", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _sendEmailVerification(BuildContext context, User? user) async {
    try {
      await user?.sendEmailVerification();
      if (context.mounted) _showSnackBar(context, "Verification email sent!");
    } catch (e) {
      if (context.mounted) _showSnackBar(context, "Error: ${e.toString()}");
    }
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: "BookNest",
      applicationVersion: "1.0.0",
      applicationIcon: const Icon(LucideIcons.bookOpen, size: 48, color: Colors.white),
      children: [
        Text("BookNest is your personal eBook reader application.", style: TextStyle(color: Colors.grey[400])),
        const SizedBox(height: 8),
        Text("Enjoy reading your favorite books anytime, anywhere!", style: TextStyle(color: Colors.grey[400])),
      ],
    );
  }

  String _getThemeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark: return 'Dark Mode';
      case ThemeMode.light: return 'Light Mode';
      case ThemeMode.system: return 'System Default';
    }
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    final currentMode = ref.read(themeProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text('Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('Dark Mode'),
              secondary: const Icon(LucideIcons.moon),
              value: ThemeMode.dark,
              groupValue: currentMode,
              activeColor: Theme.of(context).primaryColor,
              onChanged: (mode) {
                ref.read(themeProvider.notifier).setTheme(mode!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Light Mode'),
              secondary: const Icon(LucideIcons.sun),
              value: ThemeMode.light,
              groupValue: currentMode,
              activeColor: Theme.of(context).primaryColor,
              onChanged: (mode) {
                ref.read(themeProvider.notifier).setTheme(mode!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('System Default'),
              secondary: const Icon(LucideIcons.smartphone),
              value: ThemeMode.system,
              groupValue: currentMode,
              activeColor: Theme.of(context).primaryColor,
              onChanged: (mode) {
                ref.read(themeProvider.notifier).setTheme(mode!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context, AuthRepository authRepo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text("Logout", style: TextStyle(color: Colors.white)),
        content: Text("Are you sure you want to logout?", style: TextStyle(color: Colors.grey[400])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text("Cancel", style: TextStyle(color: Colors.grey[400]))),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text("Logout")),
        ],
      ),
    );

    if (confirmed == true) {
      await authRepo.signOut();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'wrong-password': return 'Incorrect password';
      case 'weak-password': return 'Password is too weak';
      case 'email-already-in-use': return 'Email is already in use';
      case 'invalid-email': return 'Invalid email address';
      case 'requires-recent-login': return 'Please logout and login again to perform this action';
      default: return 'An error occurred: $code';
    }
  }
}

class SettingTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;
  final Color? textColor;
  final VoidCallback onTap;

  const SettingTile({
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.iconColor,
    this.textColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (iconColor ?? Colors.white).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12)
          ),
          child: Icon(icon, color: iconColor ?? Colors.white, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16
          ),
        ),
        subtitle: subtitle != null
            ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(subtitle!, style: TextStyle(fontSize: 13, color: Colors.grey[500])),
              )
            : null,
        trailing: Icon(LucideIcons.chevronRight, size: 20, color: Colors.grey[600]),
        onTap: onTap,
      ),
    );
  }
}