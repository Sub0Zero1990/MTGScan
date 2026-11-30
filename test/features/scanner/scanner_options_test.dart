import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/scanner/application/scanner_options.dart';

import '../../fakes/fakes.dart';

void main() {
  const confirmToSell = ScannerOptions();
  const bulkDirect = ScannerOptions(
    confirmCards: false,
    destination: ScanDestination.bulk,
  );

  test('niente salvato: conferma, da vendere', () async {
    final store = ScannerOptionsStore(FakeSettingsStore());
    expect(await store.load(), confirmToSell);
  });

  test('salva e rilegge', () async {
    final settings = FakeSettingsStore();
    final store = ScannerOptionsStore(settings);
    await store.save(bulkDirect);
    expect(await settings.getString('scanner.confirmCards'), 'false');
    expect(await settings.getString('scanner.destination'), 'bulk');
    expect(await ScannerOptionsStore(settings).load(), bulkDirect);
    await store.save(const ScannerOptions(confirmCards: false));
    expect(await store.load(), const ScannerOptions(confirmCards: false));
  });

  group('migrazione dalla vecchia modalità (ScanMode)', () {
    for (final (mode, expected) in [
      ('single', confirmToSell),
      ('burst', confirmToSell),
      ('lot', bulkDirect),
      ('boh', confirmToSell),
    ]) {
      test('$mode → $expected, la vecchia chiave sparisce', () async {
        final settings = FakeSettingsStore({'scanner.mode': mode});
        expect(await ScannerOptionsStore(settings).load(), expected);
        expect(await settings.getString('scanner.mode'), isNull);
        expect(
          await settings.getString('scanner.confirmCards'),
          '${expected.confirmCards}',
        );
        expect(
          await settings.getString('scanner.destination'),
          expected.destination.name,
        );
      });
    }

    test('le nuove chiavi già salvate vincono', () async {
      final settings = FakeSettingsStore({
        'scanner.mode': 'lot',
        'scanner.confirmCards': 'true',
      });
      expect(await ScannerOptionsStore(settings).load(), confirmToSell);
    });
  });

  test('destinazione → stato della riga', () {
    expect(ScanDestination.toSell.status, ItemStatus.toSell);
    expect(ScanDestination.bulk.status, ItemStatus.bulk);
    expect(ScanDestination.fromName('bulk'), ScanDestination.bulk);
    expect(ScanDestination.fromName('x'), isNull);
  });
}
