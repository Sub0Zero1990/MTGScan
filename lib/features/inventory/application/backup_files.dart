import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Accesso ai file per il backup (condivisione dell'export, scelta del file
/// da importare). Separato da `BackupService`, che resta puro e testabile;
/// nei widget test si sostituisce con un'implementazione finta.
abstract interface class BackupFiles {
  /// Condivide (o fa salvare) il file JSON del backup.
  Future<void> shareJson(
    String json, {
    required String fileName,
    String? subject,
  });

  /// Fa scegliere un file JSON e ne restituisce il contenuto (UTF-8);
  /// `null` se l'utente annulla.
  Future<String?> pickJson();
}

/// Implementazione di piattaforma: `share_plus` + `file_picker`.
class PlatformBackupFiles implements BackupFiles {
  const PlatformBackupFiles();

  @override
  Future<void> shareJson(
    String json, {
    required String fileName,
    String? subject,
  }) async {
    final bytes = Uint8List.fromList(utf8.encode(json));
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'application/json')],
        fileNameOverrides: [fileName],
        subject: subject,
        title: subject,
      ),
    );
  }

  @override
  Future<String?> pickJson() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return null;
    return utf8.decode(await file.readAsBytes(), allowMalformed: true);
  }
}

final backupFilesProvider = Provider<BackupFiles>(
  (ref) => const PlatformBackupFiles(),
);

/// Nome del file di export: `mtg-scanner-backup-2026-11-20.json`.
String backupFileName(DateTime now) {
  String two(int v) => v.toString().padLeft(2, '0');
  return 'mtg-scanner-backup-${now.year}-${two(now.month)}-${two(now.day)}'
      '.json';
}
