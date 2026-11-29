// OWNER: WP-C (inventario, home, posizioni, backup).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/contracts.dart';
import '../fakes/fakes.dart';
import 'core_providers.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => FakeInventoryRepository(clock: ref.watch(clockProvider)),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => FakeBackupService(ref.watch(inventoryRepositoryProvider)),
);
