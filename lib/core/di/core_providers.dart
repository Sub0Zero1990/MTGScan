// OWNER: WP0 / WP-H. Provider trasversali.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/contracts.dart';
import '../db/app_database.dart';
import '../db/database_connection.dart';
import '../platform/drift_settings_store.dart';
import '../platform/flutter_secure_store.dart';
import '../platform/network_status.dart';

/// Orologio iniettabile (override nei test per date deterministiche).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Database Drift su file (`mtg_scanner.sqlite`, in un isolate di
/// `drift_flutter`). L'app reale parte **vuota**: niente dati demo. Nei
/// test: override con `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(openAppDatabaseConnection());
  ref.onDispose(db.close);
  return db;
});

/// Token e chiavi cifrate (Keystore / Keychain). Nei test: `FakeSecureStore`.
final secureStoreProvider = Provider<SecureStore>(
  (ref) => FlutterSecureStore(),
);

/// Impostazioni chiave/valore sulla tabella `app_settings`.
final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => DriftSettingsStore(ref.watch(appDatabaseProvider)),
);

/// Tipo di rete (Wi-Fi / mobile) per i download pesanti. Nei test
/// `baseTestOverrides()` usa `FixedNetworkStatus` (Wi-Fi).
final networkStatusProvider = Provider<NetworkStatus>(
  (ref) => ConnectivityNetworkStatus(),
);
