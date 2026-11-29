import 'dart:math' as math;

import 'ocr_frame.dart';
import 'ocr_parser.dart';

/// Da dove è stata ricostruita la posizione di una carta.
enum CardAnchor {
  /// Titolo e riga collezionista: posizione e scala misurate.
  titleAndCollector,

  /// Solo il titolo: scala stimata dall'altezza del titolo.
  titleOnly,

  /// Solo la riga collezionista: scala stimata dalla sua altezza.
  collectorOnly,

  /// Frame senza posizioni (testo semplice): tutte le righe insieme.
  wholeFrame,
}

/// Le righe di una carta, in coordinate **della carta** (millimetri, origine
/// all'inizio del titolo, y verso il basso nel verso del testo), pronte per
/// `OcrParser.parse`.
class CardCluster {
  const CardCluster({
    required this.frame,
    required this.anchor,
    this.center,
    this.angle = 0,
    this.pxPerMm,
  });

  final OcrFrame frame;
  final CardAnchor anchor;

  /// Centro stimato della carta nell'immagine (pixel).
  final OcrPoint? center;

  /// Direzione di lettura della carta in gradi (senso orario, 0 = dritta).
  final double angle;

  /// Scala stimata (pixel per millimetro).
  final double? pxPerMm;

  @override
  String toString() =>
      'CardCluster(${anchor.name}, ${angle.round()}°, '
      '${frame.lines.map((l) => l.text).join(' | ')})';
}

/// Separa le righe OCR di un frame in una lista di carte.
///
/// Modello della carta (63 × 88 mm, cornici M15 e successive; le cornici
/// più vecchie rientrano nelle tolleranze): il **titolo** è in alto a
/// sinistra, la **riga collezionista** (`023/271 R` + `WOT • EN`) in basso
/// a sinistra, ~78 mm sotto il titolo. Ogni riga ha una direzione di
/// lettura (dagli angoli di ML Kit, il verso confermato dalla coppia
/// titolo + riga collezionista: vedi `_Geo`), quindi tutto è calcolato nel
/// sistema di riferimento della carta: carte ruotate di 90°/180°/270° o
/// inclinate si trattano come quelle dritte.
///
/// 1. le righe collezionista vicine (stessa direzione, una sotto l'altra)
///    formano un gruppo;
/// 2. ogni titolo candidato (`OcrParser.cleanTitle`) si accoppia al gruppo
///    collezionista che sta ~26 altezze di titolo sotto di lui, allineato a
///    sinistra (abbinamento greedy per punteggio): la coppia dà posizione,
///    rotazione e scala della carta;
/// 3. i titoli rimasti fuori da ogni carta diventano carte "solo titolo"
///    (scala dall'altezza del titolo), poi i gruppi collezionista rimasti
///    carte "solo riga collezionista";
/// 4. ogni riga va alla carta che la contiene (la più vicina al centro, se
///    più d'una); le righe fuori da ogni carta (testo attorno) si scartano.
///
/// Costo: O(n log n) per l'ordinamento più O(t·c + k·n) confronti, con t
/// titoli, c gruppi collezionista e k carte (pochi): ~100 righe in meno di
/// un millisecondo (vedi i test).
///
/// Puro Dart: nessuna dipendenza da ML Kit o Flutter.
class CardClusterer {
  const CardClusterer({this._parser = const OcrParser()});

  final OcrParser _parser;

  // Geometria della carta in mm, rispetto al punto medio del lato sinistro
  // del titolo (x a destra lungo il testo, y verso il basso).
  static const double _cardLeft = -5.5;
  static const double _cardRight = 57.5;
  static const double _cardTop = -6.2;
  static const double _cardBottom = 81.8;
  static const double _margin = 2;

  /// Centro della carta.
  static const double _centerX = (_cardLeft + _cardRight) / 2;
  static const double _centerY = (_cardTop + _cardBottom) / 2;

  /// Gruppo collezionista (punto medio del lato sinistro) rispetto al
  /// titolo.
  static const double _collectorDx = -1.7;
  static const double _collectorDy = 77.9;

  /// Altezze tipiche dei riquadri delle righe ML Kit.
  static const double _titleMm = 3;
  static const double _collectorMm = 1.6;

  /// Tolleranza sulla direzione tra righe della stessa carta.
  static const double _maxAngleDiff = 22 * math.pi / 180;

  List<CardCluster> cluster(OcrFrame frame) {
    final lines = [
      for (final l in frame.lines)
        if (l.text.trim().isNotEmpty) l,
    ];
    if (lines.isEmpty) return const [];
    if (!lines.any((l) => l.hasGeometry)) {
      return [CardCluster(frame: frame, anchor: CardAnchor.wholeFrame)];
    }
    final geos = [
      for (final l in lines)
        if (l.hasGeometry) ?_Geo.of(l),
    ];

    final collectorLines = <_Geo>[];
    final titles = <_Geo>[];
    for (final g in geos) {
      if (_parser.isCollectorLine(g.line.text)) {
        collectorLines.add(g);
      } else if (OcrParser.cleanTitle(OcrParser.normalizeLine(g.line.text)) !=
          null) {
        titles.add(g);
      }
    }
    final groups = _collectorGroups(collectorLines);
    final regions = <_Region>[];

    // 2. Coppie titolo + riga collezionista, le migliori per prime.
    final pairs = <_Pair>[];
    for (final t in titles) {
      for (final c in groups) {
        final pair = _pair(t, c);
        if (pair != null) pairs.add(pair);
      }
    }
    pairs.sort((a, b) => a.score.compareTo(b.score));
    final usedTitles = <_Geo>{};
    final usedGroups = <_Group>{};
    for (final p in pairs) {
      final t = p.title;
      final c = p.group;
      if (usedTitles.contains(t) || usedGroups.contains(c)) continue;
      // Un titolo dentro una carta già trovata è una riga di quella carta.
      if (regions.any(
        (r) => r.contains(t.center, t.u) || r.contains(c.center, c.u),
      )) {
        continue;
      }
      final region = _Region(
        origin: t.start(p.u),
        u: p.u,
        v: _perp(p.u),
        scale: p.dy / _collectorDy,
        anchor: CardAnchor.titleAndCollector,
        titleHeight: t.h,
        measured: true,
        anchors: {t, ...c.lines},
      );
      // La riga collezionista di un'altra carta a metà di questa: la coppia
      // salta una carta (es. tre carte in colonna con righe illeggibili).
      if (groups.any((g) => !identical(g, c) && region.spans(g.center))) {
        continue;
      }
      regions.add(region);
      usedTitles.add(t);
      usedGroups.add(c);
    }

    // 3a. Titoli senza riga collezionista.
    final titleMm = _measuredTitleMm(regions) ?? _titleMm;
    final rest = [
      for (final t in titles)
        if (!usedTitles.contains(t)) t,
    ];
    final measuredScales = [for (final r in regions) r.scale]..sort();
    for (final t in _topFirst(rest)) {
      if (regions.any((r) => r.absorbs(t))) continue;
      final scale = t.h / titleMm;
      // Con carte misurate nel frame, un "titolo" con una scala molto
      // diversa è testo estraneo (scritte di una scatola, di un libro).
      if (measuredScales.isNotEmpty) {
        final median = measuredScales[measuredScales.length ~/ 2];
        if (scale > median * 1.4 || scale < median / 1.4) continue;
      }
      final region = _Region(
        origin: t.start(t.u),
        u: t.u,
        v: t.v,
        scale: scale,
        anchor: CardAnchor.titleOnly,
        titleHeight: t.h,
        measured: false,
        anchors: {t},
      );
      // Una carta non contiene il titolo di un'altra.
      if (regions.any(
        (r) => r.titles.any((other) => region.contains(other.center, other.u)),
      )) {
        continue;
      }
      regions.add(region);
    }

    // 3b. Righe collezionista senza titolo: la carta sta sopra.
    for (final c in groups) {
      if (usedGroups.contains(c)) continue;
      if (regions.any((r) => r.contains(c.center, c.u))) continue;
      final s = c.h / _collectorMm;
      regions.add(
        _Region(
          origin:
              c.start(c.u) -
              c.u * (_collectorDx * s) -
              c.v * (_collectorDy * s),
          u: c.u,
          v: c.v,
          scale: s,
          anchor: CardAnchor.collectorOnly,
          titleHeight: _titleMm * s,
          measured: false,
          topSlack: 3,
          anchors: {...c.lines},
        ),
      );
    }
    if (regions.isEmpty) return const [];

    // 4. Ogni riga alla carta che la contiene.
    final members = [for (final _ in regions) <_Geo>[]];
    for (final g in geos) {
      final own = regions.indexWhere((r) => r.anchors.contains(g));
      if (own >= 0) {
        members[own].add(g);
        continue;
      }
      // Prima le carte misurate (posizione e scala affidabili), poi quelle
      // stimate; a parità la più vicina al centro.
      var best = -1;
      var bestKey = (2, double.infinity);
      for (var i = 0; i < regions.length; i++) {
        final r = regions[i];
        if (!r.contains(g.center, g.u)) continue;
        final key = (r.measured ? 0 : 1, r.centerDistance(g.center));
        if (key.$1 < bestKey.$1 ||
            (key.$1 == bestKey.$1 && key.$2 < bestKey.$2)) {
          bestKey = key;
          best = i;
        }
      }
      if (best >= 0) members[best].add(g);
    }

    return [
      for (var i = 0; i < regions.length; i++)
        if (members[i].isNotEmpty) regions[i].toCluster(members[i]),
    ];
  }

  /// Gruppi di righe collezionista adiacenti (la riga del numero e quella
  /// del set), con union-find sulle coppie vicine. Il confronto non dipende
  /// dal verso delle righe: due righe una sotto l'altra con lo stesso asse e
  /// un estremo allineato (l'inizio, o la fine se il verso è sbagliato).
  static List<_Group> _collectorGroups(List<_Geo> lines) {
    final parent = List<int>.generate(lines.length, (i) => i);
    int find(int i) {
      while (parent[i] != i) {
        parent[i] = parent[parent[i]];
        i = parent[i];
      }
      return i;
    }

    for (var i = 0; i < lines.length; i++) {
      for (var j = i + 1; j < lines.length; j++) {
        final a = lines[i];
        final b = lines[j];
        if (_axisAngle(a.u, b.u) > _maxAngleDiff) continue;
        final h = math.max(a.h, b.h);
        if ((b.center - a.center).dot(a.v).abs() > 2.6 * h) continue;
        final aStart = a.start(a.u).dot(a.u);
        final bStart = b.start(a.u).dot(a.u);
        final aEnd = a.start(a.u * -1).dot(a.u);
        final bEnd = b.start(a.u * -1).dot(a.u);
        if ((bStart - aStart).abs() <= 6 * h || (bEnd - aEnd).abs() <= 6 * h) {
          parent[find(i)] = find(j);
        }
      }
    }
    final byRoot = <int, List<_Geo>>{};
    for (var i = 0; i < lines.length; i++) {
      (byRoot[find(i)] ??= []).add(lines[i]);
    }
    return [for (final g in byRoot.values) _Group(g)];
  }

  /// Coppia titolo + gruppo collezionista (punteggio più basso è meglio),
  /// `null` se non possono essere della stessa carta.
  ///
  /// Si prova il verso di lettura del titolo e, con una penalità, quello
  /// opposto: se gli angoli di ML Kit non seguissero il verso del testo
  /// (carta capovolta letta "dritta") la coppia si trova lo stesso, e la
  /// carta prende il verso in cui il gruppo collezionista sta sotto il
  /// titolo.
  static _Pair? _pair(_Geo t, _Group c) {
    final angle = _axisAngle(t.u, c.u);
    if (angle > _maxAngleDiff) return null;
    if (c.h > t.h * 1.05 || c.h < t.h * 0.2) return null;
    _Pair? best;
    for (final flipped in [false, true]) {
      final u = flipped ? t.u * -1 : t.u;
      final d = c.start(u) - t.start(u);
      final dy = d.dot(_perp(u));
      final dx = d.dot(u);
      if (dy <= 0) continue;
      final byTitle = dy / t.h;
      final byCollector = dy / c.h;
      if (byTitle < 14 || byTitle > 42) continue;
      if (byCollector < 25 || byCollector > 90) continue;
      final slope = dx / dy;
      if (slope < -0.2 || slope > 0.5) continue;
      const expectedRatio = _collectorDy / _titleMm;
      const expectedSlope = _collectorDx / _collectorDy;
      final score =
          math.log(byTitle / expectedRatio).abs() +
          2 * (slope - expectedSlope).abs() +
          angle +
          (flipped ? _flipPenalty : 0);
      if (best == null || score < best.score) {
        best = _Pair(t, c, u, dy, score);
      }
    }
    return best;
  }

  /// Penalità della coppia letta nel verso opposto a quello degli angoli:
  /// vince sempre una coppia nel verso degli angoli, se c'è.
  static const double _flipPenalty = 1;

  /// Altezza del titolo in mm misurata sulle carte con titolo e riga
  /// collezionista (la mediana), per stimare meglio le altre.
  static double? _measuredTitleMm(List<_Region> regions) {
    final values = [
      for (final r in regions)
        if (r.measured) r.titleHeight / r.scale,
    ]..sort();
    if (values.isEmpty) return null;
    return values[values.length ~/ 2].clamp(2.0, 4.5);
  }

  /// Titoli in ordine "dall'alto", ognuno nel verso della propria carta:
  /// righe con la stessa direzione sono confrontate lungo la loro verticale,
  /// gruppi di direzioni diverse uno dopo l'altro.
  static List<_Geo> _topFirst(List<_Geo> titles) {
    final sorted = [...titles]..sort((a, b) => a.angle.compareTo(b.angle));
    final buckets = <List<_Geo>>[];
    for (final t in sorted) {
      if (buckets.isNotEmpty &&
          _angleBetween(buckets.last.last.u, t.u) <= _maxAngleDiff) {
        buckets.last.add(t);
      } else {
        buckets.add([t]);
      }
    }
    // -180° e +180° sono la stessa direzione.
    if (buckets.length > 1 &&
        _angleBetween(buckets.first.first.u, buckets.last.last.u) <=
            _maxAngleDiff) {
      buckets.first.addAll(buckets.removeLast());
    }
    return [
      for (final b in buckets)
        ...(b..sort((x, y) {
          final v = b.first.v;
          final byV = x.center.dot(v).compareTo(y.center.dot(v));
          if (byV != 0) return byV;
          return x.center.dot(b.first.u).compareTo(y.center.dot(b.first.u));
        })),
    ];
  }

  static double _angleBetween(OcrPoint a, OcrPoint b) =>
      math.acos(a.dot(b).clamp(-1.0, 1.0));

  /// Angolo tra gli assi di due righe, senza il verso (0…90°).
  static double _axisAngle(OcrPoint a, OcrPoint b) =>
      math.acos(a.dot(b).abs().clamp(0.0, 1.0));
}

/// Verticale del testo (verso il basso) per la direzione di lettura [u].
OcrPoint _perp(OcrPoint u) => OcrPoint(-u.y, u.x);

class _Pair {
  const _Pair(this.title, this.group, this.u, this.dy, this.score);

  final _Geo title;
  final _Group group;

  /// Direzione di lettura della carta.
  final OcrPoint u;

  /// Distanza titolo → gruppo collezionista lungo la verticale (pixel).
  final double dy;
  final double score;
}

/// Geometria di una riga: centro, direzione di lettura [u], verticale del
/// testo [v], altezza [h], lunghezza [w] e i quattro angoli (per il
/// rettangolo nelle coordinate della carta).
///
/// La direzione viene dagli angoli di ML Kit (`cornerPoints`, in senso
/// orario dall'angolo "in alto a sinistra"). La documentazione non dice se
/// quell'angolo è del testo o dell'immagine: l'**asse** si prende quindi dal
/// lato lungo della riga (una riga di testo è più lunga che alta) e il
/// **verso** dall'ordine degli angoli, o da [OcrLine.angle] quando gli
/// angoli partono da un lato corto; un verso sbagliato (carta capovolta) lo
/// corregge l'abbinamento titolo + riga collezionista ([CardClusterer]).
class _Geo {
  _Geo(this.line, this.center, this.u, this.h, this.w, this.corners)
    : v = _perp(u),
      angle = math.atan2(u.y, u.x);

  static _Geo? of(OcrLine l) {
    final c = l.corners;
    if (c != null && c.length == 4) {
      var along = (c[1] - c[0]) + (c[2] - c[3]);
      var across = (c[3] - c[0]) + (c[2] - c[1]);
      final chars = l.text.replaceAll(' ', '').length;
      if (chars >= 3 && across.length > along.length * 1.2) {
        // Gli angoli partono da un lato corto: il primo non è l'inizio del
        // testo. Asse dal lato lungo, verso dall'angolo della riga.
        final swap = along;
        along = across;
        across = swap;
        final deg = l.angle;
        if (deg != null) {
          final rad = deg * math.pi / 180;
          if (along.dot(OcrPoint(math.cos(rad), math.sin(rad))) < 0) {
            along = along * -1;
          }
        }
      }
      final len = along.length;
      if (len == 0) return null;
      final u = along * (1 / len);
      final h = across.length / 2;
      if (h <= 0) return null;
      return _Geo(l, (c[0] + c[1] + c[2] + c[3]) * 0.25, u, h, len / 2, c);
    }
    final top = l.top;
    final left = l.left;
    final h = l.height;
    if (top == null || left == null || h == null || h <= 0) return null;
    final w = l.width ?? h * 0.55 * l.text.length;
    final rad = (l.angle ?? 0) * math.pi / 180;
    final u = OcrPoint(math.cos(rad), math.sin(rad));
    final v = _perp(u);
    final center = OcrPoint(left + w / 2, top + h / 2);
    final a = u * (w / 2);
    final b = v * (h / 2);
    return _Geo(l, center, u, h, w, [
      center - a - b,
      center + a - b,
      center + a + b,
      center - a + b,
    ]);
  }

  final OcrLine line;
  final OcrPoint center;
  final OcrPoint u;
  final OcrPoint v;
  final double h;
  final double w;
  final List<OcrPoint> corners;
  final double angle;

  /// Punto medio del lato da cui inizia la riga letta nel verso [dir]
  /// (stesso asse della riga, in uno dei due versi).
  OcrPoint start(OcrPoint dir) =>
      center - (dir.dot(u) >= 0 ? u : u * -1) * (w / 2);
}

/// Righe collezionista adiacenti di una carta.
class _Group {
  _Group(this.lines)
    : u = lines.first.u,
      v = lines.first.v,
      h = lines.map((l) => l.h).reduce((a, b) => a + b) / lines.length,
      center =
          lines.map((l) => l.center).reduce((a, b) => a + b) *
          (1 / lines.length);

  final List<_Geo> lines;
  final OcrPoint u;
  final OcrPoint v;
  final double h;
  final OcrPoint center;

  /// Media dei punti di inizio delle righe lette nel verso [dir].
  OcrPoint start(OcrPoint dir) =>
      lines.map((l) => l.start(dir)).reduce((a, b) => a + b) *
      (1 / lines.length);
}

/// Rettangolo di una carta: origine all'inizio del titolo (vero o
/// stimato), assi [u]/[v], [scale] pixel per mm.
class _Region {
  _Region({
    required this.origin,
    required this.u,
    required this.v,
    required this.scale,
    required this.anchor,
    required this.titleHeight,
    required this.measured,
    required this.anchors,
    this.topSlack = 0,
  });

  /// Righe che hanno generato la carta (titolo, riga collezionista): sono
  /// sempre sue.
  final Set<_Geo> anchors;

  /// Il titolo che ha generato la carta, se c'è.
  Iterable<_Geo> get titles =>
      anchor == CardAnchor.collectorOnly ? const [] : anchors.take(1);

  final OcrPoint origin;
  final OcrPoint u;
  final OcrPoint v;
  final double scale;
  final CardAnchor anchor;
  final double titleHeight;

  /// Posizione e scala misurate (titolo + riga collezionista).
  final bool measured;

  /// mm in più sopra il titolo (titolo stimato).
  final double topSlack;

  (double, double) local(OcrPoint p) {
    final d = p - origin;
    return (d.dot(u) / scale, d.dot(v) / scale);
  }

  /// Il punto è dentro la carta e la riga ha la sua direzione. Sopra il
  /// titolo solo una riga di margine (costo di mana, simboli).
  /// Il verso della riga non conta (vedi [_Geo]): solo l'asse.
  bool contains(OcrPoint p, OcrPoint dir) {
    if (CardClusterer._axisAngle(dir, u) > CardClusterer._maxAngleDiff) {
      return false;
    }
    final (x, y) = local(p);
    final titleMm = titleHeight / scale;
    return x >= CardClusterer._cardLeft - CardClusterer._margin &&
        x <= CardClusterer._cardRight + CardClusterer._margin &&
        y >= -1.5 * titleMm - topSlack &&
        y <= CardClusterer._cardBottom + CardClusterer._margin;
  }

  /// Un titolo candidato dentro la carta è una sua riga, salvo che con
  /// la scala stimata non sembri il titolo della carta successiva della
  /// stessa colonna: stessa altezza e oltre la fine del testo delle regole.
  bool absorbs(_Geo t) {
    if (!contains(t.center, t.u)) return false;
    if (measured) return true;
    final ratio = t.h / titleHeight;
    final (_, y) = local(t.center);
    final likelyNextTitle = ratio >= 0.88 && ratio <= 1.14 && y >= 72;
    return !likelyNextTitle;
  }

  /// Il punto è nella parte alta della carta, fino al testo delle regole
  /// (dove non c'è nessuna riga collezionista: la sua sta più in basso).
  bool spans(OcrPoint p) {
    final (x, y) = local(p);
    return x >= CardClusterer._cardLeft &&
        x <= CardClusterer._cardRight &&
        y >= CardClusterer._cardTop &&
        y <= CardClusterer._cardBottom - 12;
  }

  double centerDistance(OcrPoint p) {
    final (x, y) = local(p);
    final dx = (x - CardClusterer._centerX) / 31.5;
    final dy = (y - CardClusterer._centerY) / 44;
    return dx * dx + dy * dy;
  }

  CardCluster toCluster(List<_Geo> lines) {
    // Rettangolo della riga nelle coordinate della carta, dai suoi angoli
    // (qualunque sia il loro ordine).
    OcrLine localLine(_Geo g) {
      var left = double.infinity;
      var top = double.infinity;
      var right = double.negativeInfinity;
      var bottom = double.negativeInfinity;
      for (final p in g.corners) {
        final (x, y) = local(p);
        left = math.min(left, x);
        right = math.max(right, x);
        top = math.min(top, y);
        bottom = math.max(bottom, y);
      }
      return OcrLine(
        g.line.text,
        top: top,
        left: left,
        height: bottom - top,
        width: right - left,
      );
    }

    final center =
        origin +
        u * (CardClusterer._centerX * scale) +
        v * (CardClusterer._centerY * scale);
    return CardCluster(
      frame: OcrFrame([for (final g in lines) localLine(g)]),
      anchor: anchor,
      center: center,
      angle: math.atan2(u.y, u.x) * 180 / math.pi,
      pxPerMm: scale,
    );
  }
}
