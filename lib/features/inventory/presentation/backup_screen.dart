import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/backup_files.dart';
import '../l10n/generated/inventory_l10n.dart';

/// Backup (Impostazioni → Backup): export del database in un file JSON da
/// condividere/salvare e import da file (con conferma: sostituisce i dati).
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

/// `picking`: file picker o conferma aperti (azioni disabilitate, senza
/// indicatore di avanzamento).
enum _Busy { none, exporting, picking, importing }

class _BackupScreenState extends ConsumerState<BackupScreen> {
  _Busy _busy = _Busy.none;

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _export() async {
    final l10n = InventoryL10n.of(context);
    setState(() => _busy = _Busy.exporting);
    try {
      final json = await ref.read(backupServiceProvider).exportJson();
      await ref
          .read(backupFilesProvider)
          .shareJson(
            json,
            fileName: backupFileName(ref.read(clockProvider)()),
            subject: l10n.backupShareSubject,
          );
      if (mounted) _toast(l10n.backupExportDone);
    } on Object {
      if (mounted) _toast(l10n.backupFailed);
    } finally {
      if (mounted) setState(() => _busy = _Busy.none);
    }
  }

  Future<void> _import() async {
    final l10n = InventoryL10n.of(context);
    final core = context.l10n;
    setState(() => _busy = _Busy.picking);
    try {
      final json = await ref.read(backupFilesProvider).pickJson();
      if (json == null || !mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          content: Text(l10n.backupImportConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(core.actionCancel),
            ),
            TextButton(
              key: const ValueKey('confirm-import'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(core.actionImport),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      setState(() => _busy = _Busy.importing);
      await ref.read(backupServiceProvider).importJson(json);
      if (mounted) _toast(l10n.backupImportDone);
    } on FormatException {
      if (mounted) _toast(l10n.backupInvalidFile);
    } on Object {
      if (mounted) _toast(l10n.backupFailed);
    } finally {
      if (mounted) setState(() => _busy = _Busy.none);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = InventoryL10n.of(context);
    final idle = _busy == _Busy.none;

    Widget action({
      required Key key,
      required IconData icon,
      required String title,
      required String subtitle,
      required bool busy,
      required VoidCallback onTap,
      bool last = false,
    }) => AppListRow(
      key: key,
      leading: IconTile(icon: icon, size: 36),
      title: title,
      subtitle: subtitle,
      showChevron: !busy,
      trailing: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
      divider: !last,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l,
        vertical: AppSpacing.m,
      ),
      onTap: idle ? onTap : null,
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: DetailBackRow(),
            ),
            Text(l10n.backupTitle, style: AppTextStyles.screenTitle),
            const SizedBox(height: AppSpacing.xxl),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  action(
                    key: const ValueKey('backup-export'),
                    icon: Icons.upload_outlined,
                    title: l10n.backupExport,
                    subtitle: l10n.backupExportSubtitle,
                    busy: _busy == _Busy.exporting,
                    onTap: () => unawaited(_export()),
                  ),
                  action(
                    key: const ValueKey('backup-import'),
                    icon: Icons.download_outlined,
                    title: l10n.backupImport,
                    subtitle: l10n.backupImportSubtitle,
                    busy: _busy == _Busy.importing,
                    onTap: () => unawaited(_import()),
                    last: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            InfoBanner(text: l10n.backupDescription),
          ],
        ),
      ),
    );
  }
}
