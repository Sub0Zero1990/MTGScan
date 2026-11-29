import 'package:drift/drift.dart';

import '../domain/domain.dart';
import 'converters.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// Database unico dell'app. Owner: WP0 (schema), WP-H (migrazioni future).
///
/// Ogni package accede alle proprie tabelle tramite un `DriftAccessor`
/// (DAO) nella propria cartella `data/`, senza registrarlo qui:
/// `MyDao(db)` funziona anche se il DAO non è elencato in `daos:`.
@DriftDatabase(
  tables: [
    CachedCards,
    CardNames,
    CardSets,
    StorageLocations,
    InventoryItems,
    Decks,
    DeckEntries,
    PriceQuotes,
    CardmarketPriceGuide,
    MarketplaceFees,
    Listings,
    SaleEvents,
    CardTraderBlueprints,
    AiDeckIdeas,
    TodoDismissals,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Versione schema. Per cambiarla vedi docs/ARCHITECTURE.md § Database.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDefaults();
    },
    onUpgrade: (m, from, to) async {
      // Nessuna migrazione: v1 è il primo schema. Le prossime versioni
      // aggiungono qui i passi `from < N` (vedi ARCHITECTURE.md).
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Dati iniziali: tabella commissioni di default (`FeeTable.defaults`,
  /// i valori del mockup). `DriftFeeCalculator` (WP-D) la sostituisce una
  /// sola volta con le tariffe pubbliche finché l'utente non la modifica.
  Future<void> seedDefaults() async {
    final now = DateTime.now();
    for (final fee in FeeTable.defaults.fees.values) {
      await into(marketplaceFees).insertOnConflictUpdate(
        MarketplaceFeesCompanion.insert(
          marketplace: fee.marketplace,
          percentBp: fee.percentBp,
          fixedFee: Value(fee.fixed),
          minFee: Value(fee.minFee),
          updatedAt: now,
        ),
      );
    }
  }
}
