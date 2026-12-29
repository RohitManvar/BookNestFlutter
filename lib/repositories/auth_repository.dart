import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden with [DemoAuthRepository] in demo mode and in tests.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(),
);

final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges,
);

class AppUser {
  const AppUser({
    required this.uid,
    this.email,
    this.displayName,
    this.emailVerified = true,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final bool emailVerified;

  /// Best available name, never empty.
  String get name {
    final n = displayName?.trim() ?? '';
    if (n.isNotEmpty) return n;
    final local = email?.split('@').first ?? '';
    return local.isEmpty ? 'Reader' : local;
  }
}

/// An auth error with a message that is safe to show to the user.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract class AuthRepository {
  Stream<AppUser?> get authStateChanges;
  Future<void> signIn({required String email, required String password});
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<void> signOut();
  Future<void> sendPasswordReset(String email);
  Future<void> sendEmailVerification();
  Future<void> updateName(String name);
  Future<void> updateEmail({required String email, required String password});
  Future<void> updatePassword({required String current, required String next});

  /// Confirms the password before a destructive action.
  Future<void> reauthenticate(String password);
  Future<void> deleteAccount();
}

class FirebaseAuthRepository implements AuthRepository {
  final _auth = FirebaseAuth.instance;

  // userChanges (rather than authStateChanges) also fires on profile edits.
  @override
  Stream<AppUser?> get authStateChanges => _auth.userChanges().map(
    (u) => u == null
        ? null
        : AppUser(
            uid: u.uid,
            email: u.email,
            displayName: u.displayName,
            emailVerified: u.emailVerified,
          ),
  );

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(messageForCode(e.code));
    }
  }

  static String messageForCode(String code) => switch (code) {
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'That email and password don’t match an account.',
    'invalid-email' => 'Enter a valid email address.',
    'user-disabled' => 'This account has been disabled.',
    'email-already-in-use' => 'There’s already an account with this email.',
    'weak-password' => 'Use a password with at least 8 characters.',
    'too-many-requests' => 'Too many attempts. Wait a few minutes, then retry.',
    'network-request-failed' => 'No connection. Check your internet and retry.',
    'requires-recent-login' => 'Log in again, then retry.',
    _ => 'Something went wrong. Please try again.',
  };

  User get _user =>
      _auth.currentUser ?? (throw const AuthFailure('Log in to continue.'));

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(
        () =>
            _auth.signInWithEmailAndPassword(email: email, password: password),
      );

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(name);
    await cred.user?.sendEmailVerification();
  });

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> sendEmailVerification() =>
      _guard(() => _user.sendEmailVerification());

  @override
  Future<void> updateName(String name) =>
      _guard(() => _user.updateDisplayName(name));

  @override
  Future<void> reauthenticate(String password) => _guard(
    () => _user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: _user.email!, password: password),
    ),
  );

  @override
  Future<void> updateEmail({
    required String email,
    required String password,
  }) async {
    await reauthenticate(password);
    await _guard(() => _user.verifyBeforeUpdateEmail(email));
  }

  @override
  Future<void> updatePassword({
    required String current,
    required String next,
  }) async {
    await reauthenticate(current);
    await _guard(() => _user.updatePassword(next));
  }

  @override
  Future<void> deleteAccount() => _guard(() => _user.delete());
}

/// A single local reader, with no password and no server.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository(this._prefs);

  static const _key = 'demo_user_name';
  final SharedPreferences _prefs;
  final _changes = StreamController<AppUser?>.broadcast();

  AppUser? get _current {
    final name = _prefs.getString(_key);
    return name == null ? null : AppUser(uid: 'demo', displayName: name);
  }

  Future<void> start() => updateName('Guest reader');

  @override
  Stream<AppUser?> get authStateChanges async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<void> updateName(String name) async {
    await _prefs.setString(_key, name);
    _changes.add(_current);
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_key);
    _changes.add(null);
  }

  @override
  Future<void> deleteAccount() => signOut();
  @override
  Future<void> signIn({required String email, required String password}) =>
      start();
  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => updateName(name);
  @override
  Future<void> reauthenticate(String password) async {}
  @override
  Future<void> sendEmailVerification() async {}
  @override
  Future<void> sendPasswordReset(String email) async {}
  @override
  Future<void> updateEmail({
    required String email,
    required String password,
  }) async {}
  @override
  Future<void> updatePassword({
    required String current,
    required String next,
  }) async {}
}
