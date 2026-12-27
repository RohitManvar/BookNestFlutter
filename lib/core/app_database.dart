import 'dart:convert';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main` once preferences have loaded.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

/// Overridden with [LocalDatabase] in demo mode and in tests.
final databaseProvider = Provider<AppDatabase>((ref) => RemoteDatabase());

/// A tree of JSON values addressed by slash-separated paths, which is the
/// subset of Firebase Realtime Database the app relies on.
abstract class AppDatabase {
  Future<Object?> get(String path);
  Future<void> set(String path, Object? value);

  /// Merges [values] into the node at [path]. Null values delete their key.
  Future<void> update(String path, Map<String, Object?> values);
  Future<void> remove(String path);
  String newKey(String path);

  /// Reads a node as a map. Firebase returns lists for dense integer keys,
  /// so those are converted back to maps here.
  Future<Map<String, Object?>> getMap(String path) async {
    final value = await get(path);
    if (value is Map) return value.map((k, v) => MapEntry(k.toString(), v));
    if (value is List) {
      return {
        for (var i = 0; i < value.length; i++)
          if (value[i] != null) '$i': value[i],
      };
    }
    return {};
  }
}

class RemoteDatabase extends AppDatabase {
  final _db = FirebaseDatabase.instance;

  @override
  Future<Object?> get(String path) async => (await _db.ref(path).get()).value;

  @override
  Future<void> set(String path, Object? value) => _db.ref(path).set(value);

  @override
  Future<void> update(String path, Map<String, Object?> values) =>
      _db.ref(path).update(values);

  @override
  Future<void> remove(String path) => _db.ref(path).remove();

  @override
  String newKey(String path) => _db.ref(path).push().key!;
}

class LocalDatabase extends AppDatabase {
  LocalDatabase(this._prefs)
    : _root =
          jsonDecode(_prefs.getString(_storageKey) ?? '{}')
              as Map<String, dynamic>;

  static const _storageKey = 'booknest_local_db';
  final SharedPreferences _prefs;
  final Map<String, dynamic> _root;

  List<String> _split(String path) =>
      path.split('/').where((s) => s.isNotEmpty).toList();

  Future<void> _save() => _prefs.setString(_storageKey, jsonEncode(_root));

  void _write(String path, Object? value) {
    final parts = _split(path);
    var node = _root;
    for (final part in parts.take(parts.length - 1)) {
      final next = node[part];
      if (next is Map<String, dynamic>) {
        node = next;
      } else if (value == null) {
        return;
      } else {
        node = node[part] = <String, dynamic>{};
      }
    }
    if (value == null) {
      node.remove(parts.last);
    } else {
      // Round-trip so that stored values never alias the caller's objects.
      node[parts.last] = jsonDecode(jsonEncode(value));
    }
  }

  @override
  Future<Object?> get(String path) async {
    Object? node = _root;
    for (final part in _split(path)) {
      if (node is! Map) return null;
      node = node[part];
    }
    return node;
  }

  @override
  Future<void> set(String path, Object? value) {
    _write(path, value);
    return _save();
  }

  @override
  Future<void> update(String path, Map<String, Object?> values) {
    values.forEach((key, value) => _write('$path/$key', value));
    return _save();
  }

  @override
  Future<void> remove(String path) => set(path, null);

  @override
  String newKey(String path) =>
      DateTime.now().microsecondsSinceEpoch.toRadixString(36);
}
