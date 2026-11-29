// OWNER: WP-C (inventario, home, posizioni, backup).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/inventory/data/drift_backup_service.dart';
import '../../features/inventory/data/drift_inventory_repository.dart';
import '../contracts/contracts.dart';
import 'core_providers.dart';

/// Inventario e posizioni su Drift (`inventory_items`, `storage_locations`).
final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => DriftInventoryRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Backup JSON delle tabelle utente del database.
final backupServiceProvider = Provider<BackupService>(
  (ref) => DriftBackupService(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);
