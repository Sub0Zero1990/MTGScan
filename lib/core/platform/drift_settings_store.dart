import 'package:drift/drift.dart';

import '../contracts/contracts.dart';
import '../db/app_database.dart';

/// [SettingsStore] reale sulla tabella `app_settings`.
class DriftSettingsStore implements SettingsStore {
  DriftSettingsStore(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$AppSettingsTable, AppSettingRow> _byKey(String key) =>
      _db.select(_db.appSettings)..where((t) => t.key.equals(key));

  @override
  Future<String?> getString(String key) async =>
      (await _byKey(key).getSingleOrNull())?.value;

  @override
  Stream<String?> watchString(String key) =>
      _byKey(key).watchSingleOrNull().map((r) => r?.value).distinct();

  @override
  Future<void> setString(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.appSettings)..where((t) => t.key.equals(key))).go();
    } else {
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(key: key, value: value),
          );
    }
  }
}
