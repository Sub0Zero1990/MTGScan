/// Testo letto dall'OCR in un frame, in puro Dart (nessuna dipendenza da
/// ML Kit), così che [OcrParser] e [CardClusterer] siano testabili con
/// fixture.
library;

import 'dart:math' as math;

/// Punto in pixel dell'immagine (y verso il basso).
class OcrPoint {
  const OcrPoint(this.x, this.y);

  final double x;
  final double y;

  OcrPoint operator +(OcrPoint o) => OcrPoint(x + o.x, y + o.y);
  OcrPoint operator -(OcrPoint o) => OcrPoint(x - o.x, y - o.y);
  OcrPoint operator *(double k) => OcrPoint(x * k, y * k);

  double get length => math.sqrt(x * x + y * y);

  /// Prodotto scalare.
  double dot(OcrPoint o) => x * o.x + y * o.y;

  @override
  bool operator ==(Object other) =>
      other is OcrPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '(${x.toStringAsFixed(1)}, ${y.toStringAsFixed(1)})';
}

/// Una riga di testo con la sua posizione.
///
/// - [top]/[left]/[height]: rettangolo allineato agli assi (per l'ordine
///   dall'alto in basso). Facoltativi: senza, conta l'ordine delle righe.
/// - [corners]: i quattro angoli della riga (ML Kit: in senso orario a
///   partire dall'angolo "in alto a sinistra", probabilmente del testo ma
///   non documentato: `CardClusterer` non ne dipende), così una riga
///   ruotata di 90°/180°/270° o inclinata ha comunque un asse e un verso di
///   lettura. Facoltativi.
/// - [angle]: rotazione della riga in gradi, in senso orario nell'immagine
///   (y verso il basso). Usata solo se mancano gli angoli (ML Kit la dà
///   solo su Android).
class OcrLine {
  const OcrLine(
    this.text, {
    this.top,
    this.left,
    this.height,
    this.width,
    this.corners,
    this.angle,
  });

  final String text;
  final double? top;
  final double? left;
  final double? height;
  final double? width;
  final List<OcrPoint>? corners;
  final double? angle;

  /// `true` se la riga ha una posizione utilizzabile per il clustering.
  bool get hasGeometry =>
      (corners != null && corners!.length == 4) ||
      (top != null && left != null && height != null);

  @override
  String toString() => 'OcrLine($text @ $top)';
}

/// Tutte le righe lette in un frame.
class OcrFrame {
  const OcrFrame(this.lines);

  /// Righe dall'alto in basso, una per `\n`.
  factory OcrFrame.fromText(String text) =>
      OcrFrame([for (final l in text.split('\n')) OcrLine(l)]);

  static const OcrFrame empty = OcrFrame([]);

  final List<OcrLine> lines;

  bool get isEmpty => lines.every((l) => l.text.trim().isEmpty);

  /// Righe ordinate dall'alto in basso (per `top` se tutte lo hanno),
  /// spezzate sui `\n` interni e senza righe vuote.
  List<String> orderedTexts() {
    final withPos = lines.every((l) => l.top != null);
    final sorted = [...lines];
    if (withPos) {
      sorted.sort((a, b) {
        final byTop = a.top!.compareTo(b.top!);
        if (byTop != 0) return byTop;
        return (a.left ?? 0).compareTo(b.left ?? 0);
      });
    }
    return [
      for (final l in sorted)
        for (final part in l.text.split('\n'))
          if (part.trim().isNotEmpty) part.trim(),
    ];
  }

  String get text => orderedTexts().join('\n');
}
