import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/inventory/application/backup_files.dart';
import 'package:mtg_scanner/features/inventory/presentation/backup_screen.dart';

import '../../../fakes/fakes.dart';

/// File finti: registra le condivisioni, restituisce il contenuto scelto.
class _FakeFiles implements BackupFiles {
  _FakeFiles({this.picked});

  String? picked;
  final shared = <({String json, String fileName})>[];

  @override
  Future<void> shareJson(
    String json, {
    required String fileName,
    String? subject,
  }) async => shared.add((json: json, fileName: fileName));

  @override
  Future<String?> pickJson() async => picked;
}

class _FailingBackup implements BackupService {
  @override
  Future<String> exportJson() => throw StateError('disco pieno');

  @override
  Future<void> importJson(String json) => throw StateError('boh');
}

void main() {
  late FakeInventoryRepository inventory;
  late FakeBackupService backup;

  setUp(() {
    inventory = FakeInventoryRepository(clock: () => DemoData.now);
    backup = FakeBackupService(inventory);
  });

  Future<void> pump(
    WidgetTester tester,
    _FakeFiles files, {
    BackupService? service,
  }) async {
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      const BackupScreen(),
      overrides: [
        inventoryRepositoryProvider.overrideWithValue(inventory),
        backupServiceProvider.overrideWithValue(service ?? backup),
        backupFilesProvider.overrideWithValue(files),
      ],
    );
  }

  testWidgets('esporta e condivide il file', (tester) async {
    final files = _FakeFiles();
    await pump(tester, files);
    expect(find.text('Backup'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('backup-export')));
    await tester.pumpAndSettle();
    expect(files.shared.single.fileName, 'mtg-scanner-backup-2026-11-20.json');
    expect(files.shared.single.json, contains('Rhystic Study'));
    expect(find.text('Backup esportato'), findsOneWidget);
  });

  testWidgets('importa dopo conferma', (tester) async {
    final json = await backup.exportJson();
    for (final i in await inventory.getItems()) {
      await inventory.deleteItem(i.id);
    }
    final files = _FakeFiles(picked: json);
    await pump(tester, files);
    await tester.tap(find.byKey(const ValueKey('backup-import')));
    await tester.pumpAndSettle();
    expect(
      find.text("L'import sostituisce tutti i dati attuali. Continuare?"),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('confirm-import')));
    await tester.pumpAndSettle();
    expect(find.text('Backup importato'), findsOneWidget);
    expect(await inventory.getItems(), isNotEmpty);
  });

  testWidgets('import annullato alla conferma: nessuna modifica', (
    tester,
  ) async {
    final files = _FakeFiles(picked: '{"x": 1}');
    await pump(tester, files);
    await tester.tap(find.byKey(const ValueKey('backup-import')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(find.text('Il file non è un backup valido'), findsNothing);
    expect(inventory.items, hasLength(DemoData.inventory.length));
  });

  testWidgets('nessun file scelto: niente dialog', (tester) async {
    await pump(tester, _FakeFiles());
    await tester.tap(find.byKey(const ValueKey('backup-import')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('file non valido', (tester) async {
    await pump(tester, _FakeFiles(picked: 'non json'));
    await tester.tap(find.byKey(const ValueKey('backup-import')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-import')));
    await tester.pumpAndSettle();
    expect(find.text('Il file non è un backup valido'), findsOneWidget);
    expect(inventory.items, hasLength(DemoData.inventory.length));
  });

  testWidgets('errore generico', (tester) async {
    await pump(tester, _FakeFiles(), service: _FailingBackup());
    await tester.tap(find.byKey(const ValueKey('backup-export')));
    await tester.pumpAndSettle();
    expect(find.text('Operazione non riuscita. Riprova.'), findsOneWidget);
  });

  test('nome del file', () {
    expect(
      backupFileName(DateTime(2026, 3, 7, 9)),
      'mtg-scanner-backup-2026-03-07.json',
    );
    expect(ItemStatus.owned, isNot(contains(ItemStatus.sold)));
  });
}
