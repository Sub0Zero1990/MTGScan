import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';
import '../theme/app_theme.dart';

/// Miniatura di una carta. Senza immagine (o se il caricamento fallisce)
/// disegna il segnaposto del mockup colorato secondo i colori della carta.
class CardThumbnail extends StatelessWidget {
  const CardThumbnail({
    super.key,
    this.cardPrint,
    this.colors,
    this.width = AppSizes.thumbnailSmall,
    this.showImage = true,
    this.dimmed = false,
  });

  /// Carta da mostrare (colori e `imageSmall`).
  final CardPrint? cardPrint;

  /// Colori alternativi se [cardPrint] è `null`.
  final List<MtgColor>? colors;
  final double width;

  /// `false` nei golden test / offline per forzare il segnaposto.
  final bool showImage;

  /// Versione attenuata (carte escluse).
  final bool dimmed;

  static const double aspectRatio = 63 / 88;

  @override
  Widget build(BuildContext context) {
    final height = width / aspectRatio;
    final url = cardPrint?.imageSmall;
    final placeholder = _Placeholder(
      colors: cardPrint?.colors ?? colors ?? const [],
      width: width,
      height: height,
    );
    Widget child = placeholder;
    if (showImage && url != null && url.isNotEmpty) {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(width * 0.1),
        child: Image.network(
          url,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => placeholder,
          loadingBuilder: (_, image, progress) =>
              progress == null ? image : placeholder,
        ),
      );
    }
    return Opacity(
      opacity: dimmed ? 0.45 : 1,
      child: SizedBox(width: width, height: height, child: child),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.colors,
    required this.width,
    required this.height,
  });

  final List<MtgColor> colors;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final frame = AppColors.cardFrame(colors);
    final light = Color.lerp(frame, Colors.white, 0.45)!;
    final dark = Color.lerp(frame, AppColors.background, 0.55)!;
    final inset = width * 0.12;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Color.lerp(frame, AppColors.background, 0.7),
        borderRadius: BorderRadius.circular(width * 0.1),
        border: Border.all(color: Color.lerp(frame, Colors.white, 0.15)!),
      ),
      padding: EdgeInsets.all(inset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: height * 0.07,
            decoration: BoxDecoration(
              color: light,
              borderRadius: BorderRadius.circular(width * 0.04),
            ),
          ),
          SizedBox(height: height * 0.04),
          Expanded(
            flex: 5,
            child: Container(
              decoration: BoxDecoration(
                color: frame,
                borderRadius: BorderRadius.circular(width * 0.03),
              ),
            ),
          ),
          SizedBox(height: height * 0.04),
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: dark,
                borderRadius: BorderRadius.circular(width * 0.03),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
