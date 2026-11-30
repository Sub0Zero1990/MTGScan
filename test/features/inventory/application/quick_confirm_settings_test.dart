import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/inventory/application/quick_confirm_settings.dart';

import '../../../fakes/fakes.dart';

/// Impostazioni che non si leggono (DB guasto).
class _BrokenSettings implements SettingsStore {
  @override
  Future<String?> getString(String key) async => throw StateError('db');

  @override
  Future<void> setString(String key, String? value) async =>
      throw StateError('db');

  @override
  Stream<String?> watchString(String key) => Stream.error(StateError('db'));
}

void main() {
  test('default Da vendere; valori sconosciuti → default', () async {
    final store = FakeSettingsStore();
    final s = QuickConfirmSettings(store);
    expect(await s.load(), ItemStatus.toSell);
    await store.setString(QuickConfirmSettings.key, 'bulk');
    expect(await s.load(), ItemStatus.toSell);
    await store.setString(QuickConfirmSettings.key, 'boh');
    expect(await s.load(), ItemStatus.toSell);
  });

  test(
    'salvataggio e rilettura (persistenza nella chiave inventory.*)',
    () async {
      final store = FakeSettingsStore();
      await QuickConfirmSettings(store).save(ItemStatus.toKeep);
      expect(await store.getString('inventory.quickConfirmStatus'), 'toKeep');
      // Una nuova istanza (riapertura dell'app) rilegge il valore.
      expect(await QuickConfirmSettings(store).load(), ItemStatus.toKeep);
    },
  );

  test('solo Da vendere o Da tenere', () {
    final s = QuickConfirmSettings(FakeSettingsStore());
    expect(() => s.save(ItemStatus.bulk), throwsArgumentError);
    expect(() => s.save(ItemStatus.inDeck), throwsArgumentError);
    expect(() => s.save(ItemStatus.pendingConfirm), throwsArgumentError);
  });

  test('impostazioni non leggibili → default', () async {
    expect(
      await QuickConfirmSettings(_BrokenSettings()).load(),
      ItemStatus.toSell,
    );
  });

  test('watch emette subito e a ogni cambio (provider)', () async {
    final store = FakeSettingsStore();
    final container = createTestContainer(
      overrides: [settingsStoreProvider.overrideWithValue(store)],
    );
    final values = <ItemStatus>[];
    container.listen(quickConfirmStatusProvider, (_, next) {
      if (next.value case final v?) values.add(v);
    }, fireImmediately: true);
    await pumpEventQueue();
    await container.read(quickConfirmSettingsProvider).save(ItemStatus.toKeep);
    await pumpEventQueue();
    await container.read(quickConfirmSettingsProvider).save(ItemStatus.toSell);
    await pumpEventQueue();
    expect(values, [ItemStatus.toSell, ItemStatus.toKeep, ItemStatus.toSell]);
  });
}
