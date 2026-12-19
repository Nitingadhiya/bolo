import 'package:hive_flutter/hive_flutter.dart';

/// Small key-value storage, so cubits do not depend on Hive directly and
/// tests can use [MemoryStore].
abstract class KeyValueStore {
  Object? read(String key);
  Future<void> write(String key, Object? value);
  Future<void> clear();
}

/// On-device storage backed by a Hive box (FR-16).
class HiveStore implements KeyValueStore {
  HiveStore._(this._box);

  final Box<dynamic> _box;

  static Future<HiveStore> open() async {
    await Hive.initFlutter();
    return HiveStore._(await Hive.openBox<dynamic>('bolo'));
  }

  @override
  Object? read(String key) => _box.get(key);

  @override
  Future<void> write(String key, Object? value) => value == null ? _box.delete(key) : _box.put(key, value);

  @override
  Future<void> clear() => _box.clear();
}

/// In-memory storage for tests.
class MemoryStore implements KeyValueStore {
  final Map<String, Object?> values = {};

  @override
  Object? read(String key) => values[key];

  @override
  Future<void> write(String key, Object? value) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> clear() async => values.clear();
}
