// OWNER: WP0 / WP-H. Provider trasversali.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/contracts.dart';
import '../db/app_database.dart';
import '../db/database_connection.dart';
import '../fakes/fakes.dart';

/// Orologio iniettabile (override nei test per date deterministiche).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Database Drift su file. Nei test: override con
/// `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(openAppDatabaseConnection());
  ref.onDispose(db.close);
  return db;
});

/// Token e chiavi cifrate.
/// WP-H: sostituire con `FlutterSecureStore()` (lib/core/platform/).
final secureStoreProvider = Provider<SecureStore>((ref) => FakeSecureStore());

/// Impostazioni chiave/valore.
/// WP-H: sostituire con `DriftSettingsStore(ref.watch(appDatabaseProvider))`.
final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => FakeSettingsStore({SettingsKeys.userName: DemoData.userName}),
);
