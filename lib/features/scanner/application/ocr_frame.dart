/// Testo letto dall'OCR in un frame, in puro Dart (nessuna dipendenza da
/// ML Kit), così che [OcrParser] sia testabile con stringhe di fixture.
library;

/// Una riga di testo con la sua posizione (coordinate dell'immagine già
/// raddrizzata). La posizione è facoltativa: senza, conta l'ordine.
class OcrLine {
  const OcrLine(this.text, {this.top, this.left, this.height});

  final String text;
  final double? top;
  final double? left;
  final double? height;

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
