/// Sceglie la rotazione in più da dare a ML Kit frame per frame.
///
/// ML Kit legge bene il testo dritto o poco inclinato, male quello di
/// traverso o capovolto: per le carte ruotate si prova il frame con la
/// rotazione dei metadati aumentata di 90°/270°/180°. **Una sola lettura
/// OCR per frame**: le rotazioni si alternano tra frame successivi, quindi
/// il caso comune (carte dritte) non rallenta.
///
/// - una rotazione che ha trovato carte negli ultimi [memory] frame è
///   "produttiva" e si continua a usarla (alternando, se più d'una);
/// - se nessuna è produttiva si cicla, con la rotazione dritta un frame sì
///   e uno no (`0, 90, 0, 270, 0, 180`): una carta dritta che entra viene
///   letta al massimo un frame dopo;
/// - con carte trovate e già tutte accettate (`settled`), un frame ogni
///   [probeEvery] prova un'altra rotazione, per le carte orientate in modo
///   diverso nello stesso tavolo. Mentre una carta sta per essere accettata
///   non si prova niente (2–3 frame), ma se c'è sempre qualcosa in attesa
///   (testo attorno letto a tratti, carta illeggibile) da più di
///   [stuckAfter] frame si prova lo stesso: le carte di traverso vengono
///   trovate anche in una scena piena di scritte.
///
/// Puro Dart.
class OrientationScheduler {
  OrientationScheduler({
    this.offsets = const [0, 90, 270, 180],
    this.memory = 6,
    this.probeEvery = 4,
    this.stuckAfter = 12,
  }) : assert(offsets.isNotEmpty);

  final List<int> offsets;
  final int memory;
  final int probeEvery;
  final int stuckAfter;

  int _frame = 0;
  int _unsettled = 0;
  int _cycle = 0;
  int _probe = 0;
  final Map<int, int> _lastFound = {};

  /// Rotazione (gradi in più) per il prossimo frame.
  int next({bool settled = false}) {
    _frame++;
    _unsettled = settled ? 0 : _unsettled + 1;
    final productive = [
      for (final o in offsets)
        if ((_lastFound[o] ?? -memory - 1) >= _frame - memory) o,
    ];
    if (productive.isEmpty) {
      final base = offsets.first;
      final others = offsets.skip(1).toList();
      final i = _cycle++;
      if (others.isEmpty || i.isEven) return base;
      return others[(i ~/ 2) % others.length];
    }
    if ((settled || _unsettled > stuckAfter) && _frame % probeEvery == 0) {
      final others = [
        for (final o in offsets)
          if (!productive.contains(o)) o,
      ];
      if (others.isNotEmpty) return others[_probe++ % others.length];
    }
    return productive[_frame % productive.length];
  }

  /// Esito del frame letto con [offset].
  void report(int offset, {required bool found}) {
    if (found) _lastFound[offset] = _frame;
  }

  void reset() {
    _frame = 0;
    _unsettled = 0;
    _cycle = 0;
    _probe = 0;
    _lastFound.clear();
  }
}
