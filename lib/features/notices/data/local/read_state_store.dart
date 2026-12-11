import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the ids of notices the student has read, so it survives a restart.
class ReadStateStore {
  ReadStateStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _key = 'read_notice_ids';

  Set<String> load() =>
      (_prefs.getStringList(_key) ?? const <String>[]).toSet();

  Future<void> add(String id) async {
    final ids = load()..add(id);
    await _prefs.setStringList(_key, ids.toList());
  }

  Future<void> addAll(Iterable<String> newIds) async {
    final ids = load()..addAll(newIds);
    await _prefs.setStringList(_key, ids.toList());
  }

  Future<void> remove(String id) async {
    final ids = load()..remove(id);
    await _prefs.setStringList(_key, ids.toList());
  }
}
