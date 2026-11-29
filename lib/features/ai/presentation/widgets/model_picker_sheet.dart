import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../application/ai_providers.dart';
import '../../l10n/generated/ai_l10n.dart';

/// Selettore del modello OpenRouter. Restituisce il modello scelto (con
/// `recommended: true` per "Consigliato") o `null` se chiuso.
Future<AiModelInfo?> showModelPickerSheet(
  BuildContext context, {
  String? selectedId,
}) => showModalBottomSheet<AiModelInfo>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => FractionallySizedBox(
    heightFactor: 0.85,
    child: ModelPickerSheet(selectedId: selectedId),
  ),
);

class ModelPickerSheet extends ConsumerStatefulWidget {
  const ModelPickerSheet({super.key, this.selectedId});

  /// `null` = consigliato.
  final String? selectedId;

  @override
  ConsumerState<ModelPickerSheet> createState() => _ModelPickerSheetState();
}

class _ModelPickerSheetState extends ConsumerState<ModelPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    final models = ref.watch(aiModelsProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.aiModelSheetTitle, style: AppTextStyles.titleLarge),
          const SizedBox(height: AppSpacing.m),
          AppSearchField(
            hint: l10n.aiModelSearchHint,
            onChanged: (q) => setState(() => _query = q.trim().toLowerCase()),
          ),
          const SizedBox(height: AppSpacing.s),
          Expanded(
            child: AsyncValueView(
              value: models,
              onRetry: () => ref.invalidate(aiModelsProvider),
              data: (list) {
                final visible = _query.isEmpty
                    ? list
                    : list
                          .where(
                            (m) =>
                                m.name.toLowerCase().contains(_query) ||
                                m.id.toLowerCase().contains(_query),
                          )
                          .toList();
                return ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, i) {
                    final m = visible[i];
                    final selected = m.recommended
                        ? widget.selectedId == null
                        : m.id == widget.selectedId;
                    return AppListRow(
                      key: ValueKey('ai-model-${m.id}'),
                      title: m.recommended ? l10n.aiModelRecommended : m.name,
                      subtitle: m.recommended
                          ? l10n.aiModelRecommendedSubtitle(m.name)
                          : m.id,
                      trailing: selected
                          ? const Icon(Icons.check, color: AppColors.accent)
                          : null,
                      onTap: () => Navigator.of(context).pop(m),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
