import 'dart:async';

import '../contracts/contracts.dart';
import '../utils/streams.dart';

/// SecureStore in memoria.
class FakeSecureStore implements SecureStore {
  FakeSecureStore([Map<String, String>? initial]) : _values = {...?initial};

  final Map<String, String> _values;

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}

/// SettingsStore in memoria.
class FakeSettingsStore implements SettingsStore {
  FakeSettingsStore([Map<String, String>? initial])
    : _values = ValueStore({...?initial});

  final ValueStore<Map<String, String>> _values;

  @override
  Future<String?> getString(String key) async => _values.value[key];

  @override
  Stream<String?> watchString(String key) =>
      _values.watch().map((m) => m[key]).distinct();

  @override
  Future<void> setString(String key, String? value) async {
    final next = {..._values.value};
    if (value == null) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    _values.value = next;
  }
}
