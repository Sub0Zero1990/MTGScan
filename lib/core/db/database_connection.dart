import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Connessione su file del dispositivo (`mtg_scanner.sqlite`).
/// Nei test si usa `NativeDatabase.memory()` (vedi `test/helpers/`).
QueryExecutor openAppDatabaseConnection() => driftDatabase(name: 'mtg_scanner');
