import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/theme/app_theme.dart';

/// Guida dell'inquadratura: quattro angoli gialli discreti ai bordi di
/// tutta l'area della fotocamera. Non indica una zona: le carte vengono
/// riconosciute ovunque nell'inquadratura, anche più d'una e in qualunque
/// orientamento.
///
/// [child] (anteprima finta del recognizer di test/demo) viene disegnato al
/// centro, nelle proporzioni di una carta (63 × 88).
class Viewfinder extends StatelessWidget {
  const Viewfinder({super.key, this.child, this.maxChildHeight = 344});

  final Widget? child;
  final double maxChildHeight;

  static const double cardAspectRatio = 63 / 88;

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: const ValueKey('scan-viewfinder'),
    foregroundPainter: const _EdgeCornersPainter(),
    child: child == null
        ? const SizedBox.expand()
        : LayoutBuilder(
            builder: (context, constraints) {
              final height = (constraints.maxHeight - AppSpacing.xxxl * 2)
                  .clamp(0.0, maxChildHeight);
              return Center(
                child: SizedBox(
                  width: height * cardAspectRatio,
                  height: height,
                  child: child,
                ),
              );
            },
          ),
  );
}

class _EdgeCornersPainter extends CustomPainter {
  const _EdgeCornersPainter();

  static const double _inset = AppSpacing.l;
  static const double _length = 28;
  static const double _radius = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    const l = _inset;
    const t = _inset;
    final r = size.width - _inset;
    final b = size.height - _inset;
    if (r - l < _length * 2 || b - t < _length * 2) return;
    const radius = Radius.circular(_radius);
    // Ogni angolo: tratto verticale, curva, tratto orizzontale.
    final paths = [
      Path()
        ..moveTo(l, t + _length)
        ..lineTo(l, t + _radius)
        ..arcToPoint(const Offset(l + _radius, t), radius: radius)
        ..lineTo(l + _length, t),
      Path()
        ..moveTo(r - _length, t)
        ..lineTo(r - _radius, t)
        ..arcToPoint(Offset(r, t + _radius), radius: radius)
        ..lineTo(r, t + _length),
      Path()
        ..moveTo(r, b - _length)
        ..lineTo(r, b - _radius)
        ..arcToPoint(Offset(r - _radius, b), radius: radius)
        ..lineTo(r - _length, b),
      Path()
        ..moveTo(l + _length, b)
        ..lineTo(l + _radius, b)
        ..arcToPoint(Offset(l, b - _radius), radius: radius)
        ..lineTo(l, b - _length),
    ];
    for (final p in paths) {
      canvas.drawPath(p, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EdgeCornersPainter oldDelegate) => false;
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
