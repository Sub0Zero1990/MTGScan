import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';

/// [BackupService] reale: export/import JSON delle **tabelle utente** del
/// database Drift.
///
/// Formato (`format` = [DriftBackupService.formatId]):
/// ```json
/// {
///   "format": "mtg-scanner-backup",
///   "schemaVersion": 1,
///   "exportedAt": "2026-11-20T18:00:00.000",
///   "tables": {
///     "storage_locations": [{"id": 1, "name": "Binder 1", ...}],
///     "inventory_items": [...],
///     ...
///   }
/// }
/// ```
/// Ogni riga è la riga SQL grezza (nomi colonna SQL, valori come salvati da
/// Drift: date in testo ISO-8601, booleani 0/1, importi in centesimi, enum
/// per nome). Gli id sono conservati, quindi le relazioni (annunci → righe,
/// liste → mazzi, righe → posizioni) restano valide dopo l'import.
///
/// Le **cache** rigenerabili (stampe Scryfall, indice nomi, set, quotazioni,
/// price guide, blueprint CardTrader) non fanno parte del backup: si
/// riscaricano. I segreti stanno in `SecureStore`, non nel database.
///
/// Il servizio è puro (solo database, nessuna dipendenza da piattaforma):
/// scelta e condivisione del file stanno nella UI.
class DriftBackupService implements BackupService {
  DriftBackupService(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Identificativo del formato nel campo `format`.
  static const formatId = 'mtg-scanner-backup';

  /// Tabelle utente salvate nel backup, in ordine di dipendenza (le tabelle
  /// "padre" prima delle "figlie"): l'import inserisce in quest'ordine e
  /// svuota in ordine inverso, così le foreign key restano valide.
  static const userTables = [
    'storage_locations',
    'decks',
    'deck_entries',
    'inventory_items',
    'listings',
    'sale_events',
    'marketplace_fees',
    'ai_deck_ideas',
    'todo_dismissals',
    'app_settings',
  ];

  /// Chiavi di `app_settings` che sembrano segreti: mai esportate né
  /// importate. I segreti dovrebbero stare solo in `SecureStore`
  /// ([SecureKeys]); questo filtro protegge da un package che per errore ne
  /// salvasse uno tra le impostazioni (il backup viene condiviso via
  /// share sheet, quindi esce dal dispositivo).
  static final _secretKey = RegExp(
    r'(token|secret|password|passwd|api[._-]?key|verifier|credential|'
    r'bearer)|\.key$',
    caseSensitive: false,
  );

  static bool _isSecretSetting(String table, Map<String, Object?> row) {
    if (table != 'app_settings') return false;
    final key = row['key'];
    return key is String &&
        (_secretKey.hasMatch(key) ||
            key == SecureKeys.cardTraderToken ||
            key == SecureKeys.openRouterKey);
  }

  Map<String, TableInfo<Table, dynamic>> get _tables => {
    for (final t in _db.allTables)
      if (userTables.contains(t.actualTableName)) t.actualTableName: t,
  };

  @override
  Future<String> exportJson() async {
    final tables = _tables;
    final data = <String, Object?>{};
    await _db.transaction(() async {
      for (final name in userTables) {
        final table = tables[name]!;
        final pk = table.$primaryKey.map((c) => c.name).join(', ');
        final rows = await _db
            .customSelect(
              'SELECT * FROM "$name"${pk.isEmpty ? '' : ' ORDER BY $pk'}',
              readsFrom: {table},
            )
            .get();
        data[name] = [
          for (final r in rows)
            if (!_isSecretSetting(name, r.data)) r.data,
        ];
      }
    });
    return const JsonEncoder.withIndent('  ').convert({
      'format': formatId,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': _clock().toIso8601String(),
      'tables': data,
    });
  }

  @override
  Future<void> importJson(String json) async {
    final tables = _parse(json);
    try {
      await _db.transaction(() async {
        final byName = _tables;
        for (final name in userTables.reversed) {
          await _db.customUpdate(
            'DELETE FROM "$name"',
            updates: {byName[name]!},
            updateKind: UpdateKind.delete,
          );
        }
        // Un solo batch: con il database in un isolate in background
        // (drift_flutter) evita un round-trip per riga (10.000 righe:
        // ~4,5 s → <1 s).
        await _db.batch((b) {
          for (final name in userTables) {
            for (final row in tables[name]!) {
              if (row.isEmpty || _isSecretSetting(name, row)) continue;
              final columns = row.keys.toList();
              b.customStatement(
                'INSERT INTO "$name" '
                '(${columns.map((c) => '"$c"').join(', ')}) '
                'VALUES (${List.filled(columns.length, '?').join(', ')})',
                [for (final c in columns) _sqlValue(row[c])],
              );
            }
          }
        });
        await _verify(byName);
      });
      // Il batch di istruzioni SQL libere non notifica gli stream: lo si fa
      // qui, dopo il commit, per tutte le tabelle ripristinate.
      _db.notifyUpdates({
        for (final t in _tables.values) TableUpdate.onTable(t),
      });
    } on FormatException {
      rethrow;
    } on Object catch (e) {
      // Vincoli violati (NOT NULL, foreign key, unicità), valori non
      // decodificabili: la transazione è già stata annullata.
      throw FormatException('Backup non valido: $e');
    }
  }

  /// Validazione strutturale del JSON (prima di toccare il database).
  Map<String, List<Map<String, Object?>>> _parse(String json) {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      throw const FormatException('Backup non valido: JSON illeggibile');
    }
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Backup non valido: oggetto atteso');
    }
    if (decoded['format'] != formatId) {
      throw const FormatException('Backup non valido: formato sconosciuto');
    }
    final version = decoded['schemaVersion'];
    if (version is! int) {
      throw const FormatException('Backup non valido: schemaVersion mancante');
    }
    if (version != _db.schemaVersion) {
      // v1 è il primo schema: non esistono ancora conversioni tra versioni.
      throw FormatException(
        'Backup non supportato: schema $version, app ${_db.schemaVersion}',
      );
    }
    final rawTables = decoded['tables'];
    if (rawTables is! Map<String, Object?>) {
      throw const FormatException('Backup non valido: tabelle mancanti');
    }
    final known = _tables;
    for (final name in userTables) {
      if (!rawTables.containsKey(name)) {
        throw FormatException('Backup non valido: manca la tabella $name');
      }
    }
    final out = <String, List<Map<String, Object?>>>{};
    for (final MapEntry(key: name, value: rows) in rawTables.entries) {
      final table = known[name];
      if (table == null) {
        throw FormatException('Backup non valido: tabella sconosciuta $name');
      }
      if (rows is! List<Object?>) {
        throw FormatException('Backup non valido: $name non è una lista');
      }
      final columns = {for (final c in table.$columns) c.name};
      out[name] = [
        for (final row in rows)
          if (row is Map<String, Object?> &&
              row.keys.every(columns.contains) &&
              row.values.every(_isScalar))
            row
          else
            throw FormatException('Backup non valido: riga di $name errata'),
      ];
    }
    return out;
  }

  /// I booleani JSON diventano 0/1 come li salva Drift.
  static Object? _sqlValue(Object? v) => switch (v) {
    true => 1,
    false => 0,
    _ => v,
  };

  static bool _isScalar(Object? v) =>
      v == null || v is num || v is String || v is bool;

  /// Rilegge tutte le righe importate con i mapper di Drift (enum, date,
  /// importi) e decodifica le stampe dell'inventario: un valore non valido
  /// lancia e annulla la transazione.
  Future<void> _verify(Map<String, TableInfo<Table, dynamic>> tables) async {
    for (final name in userTables) {
      await _db.select(tables[name]!).get();
    }
    for (final row in await _db.select(_db.inventoryItems).get()) {
      CardPrint.fromJson(
        (jsonDecode(row.printJson) as Map<String, Object?>)
            .cast<String, dynamic>(),
      );
      if (row.quantity <= 0) {
        throw FormatException('Backup non valido: quantità ${row.quantity}');
      }
    }
  }
}
