import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../l10n/generated/scanner_l10n.dart';

/// Avviso sopra l'anteprima quando il riconoscimento del testo non
/// funziona in modo persistente ([RecognizerHealth] diverso da `ok`), con
/// "Riprova" che riavvia il recognizer. Sparisce da solo quando i frame
/// vengono di nuovo letti.
class RecognizerWarning extends StatelessWidget {
  const RecognizerWarning({
    super.key,
    required this.health,
    required this.onRetry,
    this.retrying = false,
  });

  final RecognizerHealth health;
  final VoidCallback onRetry;
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    final reason = switch (health) {
      RecognizerHealth.ok => '',
      RecognizerHealth.textRecognitionFailing => l10n.scannerOcrFailing,
      RecognizerHealth.unsupportedFrames => l10n.scannerOcrUnsupportedFrames,
      RecognizerHealth.noFrames => l10n.scannerOcrNoFrames,
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        key: ValueKey('scan-ocr-warning-${health.name}'),
        constraints: const BoxConstraints(maxWidth: 360),
        padding: const EdgeInsets.all(AppSpacing.l),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(AppRadius.l),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.6)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.accent,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Text(
                    l10n.scannerOcrUnavailable,
                    style: AppTextStyles.rowTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              reason,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            PrimaryButton(
              key: const ValueKey('scan-ocr-retry'),
              label: l10n.scannerRetry,
              icon: Icons.refresh,
              loading: retrying,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
