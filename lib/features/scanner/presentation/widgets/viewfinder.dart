import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/theme/app_theme.dart';

/// Mirino con gli angoli gialli del mockup, nelle proporzioni di una carta
/// (63 × 88). [child] (anteprima finta) viene disegnato dentro.
class Viewfinder extends StatelessWidget {
  const Viewfinder({super.key, this.child, this.maxHeight = 344});

  final Widget? child;
  final double maxHeight;

  static const double cardAspectRatio = 63 / 88;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = (constraints.maxHeight - AppSpacing.xl).clamp(
        0.0,
        maxHeight,
      );
      final width = height * cardAspectRatio + 18;
      return Center(
        child: SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            foregroundPainter: const _CornersPainter(),
            child: Padding(padding: const EdgeInsets.all(10), child: child),
          ),
        ),
      );
    },
  );
}

class _CornersPainter extends CustomPainter {
  const _CornersPainter();

  static const double _length = 22;
  static const double _radius = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;
    // Ogni angolo: tratto verticale, curva, tratto orizzontale.
    final paths = [
      Path()
        ..moveTo(0, _length)
        ..lineTo(0, _radius)
        ..arcToPoint(
          const Offset(_radius, 0),
          radius: const Radius.circular(_radius),
        )
        ..lineTo(_length, 0),
      Path()
        ..moveTo(w - _length, 0)
        ..lineTo(w - _radius, 0)
        ..arcToPoint(Offset(w, _radius), radius: const Radius.circular(_radius))
        ..lineTo(w, _length),
      Path()
        ..moveTo(w, h - _length)
        ..lineTo(w, h - _radius)
        ..arcToPoint(
          Offset(w - _radius, h),
          radius: const Radius.circular(_radius),
        )
        ..lineTo(w - _length, h),
      Path()
        ..moveTo(_length, h)
        ..lineTo(_radius, h)
        ..arcToPoint(
          Offset(0, h - _radius),
          radius: const Radius.circular(_radius),
        )
        ..lineTo(0, h - _length),
    ];
    for (final p in paths) {
      canvas.drawPath(p, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CornersPainter oldDelegate) => false;
}

/// Anteprima finta del mockup: una carta stilizzata con "Carta inquadrata",
/// colorata come l'ultima carta riconosciuta. Usata con il recognizer finto
/// (test, demo); con la fotocamera vera il mirino resta vuoto.
class FramedCardPlaceholder extends StatelessWidget {
  const FramedCardPlaceholder({
    super.key,
    required this.label,
    this.colors = const [],
  });

  final String label;
  final List<MtgColor> colors;

  @override
  Widget build(BuildContext context) {
    final frame = colors.isEmpty
        ? AppColors.cardFrame(const [MtgColor.blue])
        : AppColors.cardFrame(colors);
    final art = Color.lerp(frame, AppColors.background, 0.25)!;
    final bar = Color.lerp(frame, AppColors.textPrimary, 0.4)!;
    final body = Color.lerp(frame, AppColors.background, 0.55)!;
    final card = Color.lerp(frame, AppColors.background, 0.72)!;
    const r = BorderRadius.all(Radius.circular(AppRadius.xs));
    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(AppRadius.m),
        border: Border.all(
          color: Color.lerp(card, AppColors.textPrimary, 0.1)!,
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.m + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 18,
            decoration: BoxDecoration(color: bar, borderRadius: r),
          ),
          const SizedBox(height: AppSpacing.s + 1),
          Expanded(
            flex: 10,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(color: art, borderRadius: r),
              child: Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          Container(
            height: 14,
            decoration: BoxDecoration(color: body, borderRadius: r),
          ),
          const SizedBox(height: AppSpacing.s),
          Expanded(
            flex: 7,
            child: Container(
              decoration: BoxDecoration(color: body, borderRadius: r),
            ),
          ),
        ],
      ),
    );
  }
}
