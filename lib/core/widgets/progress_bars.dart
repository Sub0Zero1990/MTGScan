import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Barra di progresso sottile e arrotondata (mazzi, idee).
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.textPrimary,
    this.trackColor = AppColors.surfaceHighlight,
    this.height = 6,
  });

  /// 0..1
  final double value;
  final Color color;
  final Color trackColor;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.pillAll,
    child: SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: trackColor),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value.clamp(0, 1).toDouble(),
            child: ColoredBox(color: color),
          ),
        ],
      ),
    ),
  );
}

/// Un tratto di [SegmentedProgressBar].
class ProgressSegment {
  const ProgressSegment({required this.value, required this.color});

  final num value;
  final Color color;
}

/// Barra a segmenti proporzionali separati da uno spazio (Home: giallo da
/// vendere, bianco da tenere, blu in mazzo).
class SegmentedProgressBar extends StatelessWidget {
  const SegmentedProgressBar({
    super.key,
    required this.segments,
    this.height = 8,
    this.gap = 4,
  });

  final List<ProgressSegment> segments;
  final double height;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final visible = segments.where((s) => s.value > 0).toList();
    if (visible.isEmpty) {
      return AppProgressBar(value: 0, height: height);
    }
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(
              flex: (visible[i].value * 1000).round().clamp(1, 1 << 30),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: visible[i].color,
                  borderRadius: AppRadius.pillAll,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
