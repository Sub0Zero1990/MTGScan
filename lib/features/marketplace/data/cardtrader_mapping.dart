import '../../../core/domain/domain.dart';

/// Mappature tra i modelli dell'app e le proprietà dei product CardTrader
/// (API v2). Vedi docs/cardmarket-csv.md § "CardTrader" per le fonti e cosa
/// è verificato.
abstract final class CardTraderMapping {
  /// Valori ammessi dalla proprietà `condition`, dal migliore al peggiore.
  ///
  /// Verificati: elenco della reference ufficiale (citato dai risultati di
  /// ricerca), enum `ConditionEnum` del client Java `nicho92/cardtrader-api-java`
  /// ed esempio `editable_properties` di un blueprint.
  static const List<String> conditions = [
    'Mint',
    'Near Mint',
    'Slightly Played',
    'Moderately Played',
    'Played',
    'Heavily Played',
    'Poor',
  ];

  /// Scala dell'app (= Cardmarket) → `condition` di CardTrader.
  ///
  /// La corrispondenza è uno a uno nell'ordine delle due scale
  /// (EX = Slightly Played, GD = Moderately Played, LP = Played,
  /// PL = Heavily Played): è la stessa riportata in [Condition.cardTraderName].
  static String condition(Condition c) => c.cardTraderName;

  /// `condition` di CardTrader → scala dell'app. `null` se sconosciuta.
  static Condition? conditionFrom(String? name) {
    if (name == null) return null;
    final lower = name.trim().toLowerCase();
    for (final c in Condition.values) {
      if (c.cardTraderName.toLowerCase() == lower) return c;
    }
    return null;
  }

  /// Condizione da inviare quando il blueprint ammette solo alcuni valori
  /// ([allowed], da `editable_properties`): la prima ammessa **uguale o
  /// peggiore** di quella reale (dichiarare una condizione peggiore non
  /// espone a reclami). `null` se nessuna è ammessa. Con [allowed] `null`
  /// (vincoli non noti) restituisce la mappatura diretta.
  static String? conditionFor(Condition c, Iterable<String>? allowed) {
    final direct = condition(c);
    if (allowed == null) return direct;
    final set = {for (final a in allowed) a.toLowerCase()};
    for (var i = conditions.indexOf(direct); i < conditions.length; i++) {
      if (set.contains(conditions[i].toLowerCase())) return conditions[i];
    }
    return null;
  }

  /// Lingua dell'app → `mtg_language` di CardTrader.
  ///
  /// Verificati `en`, `it`, `fr`, `jp` (esempi di blueprint e product).
  /// Da verificare: `de`, `es`, `pt`, `kr`, `ru`, `zh-CN`, `zh-TW`
  /// (convenzione CardTrader a due lettere, `jp`/`kr` invece di `ja`/`ko`).
  static String language(CardLanguage l) => l.cardTraderCode;

  /// `mtg_language` → lingua dell'app (accetta anche i codici ISO `ja`,
  /// `ko`, `zh`). `null` se sconosciuta.
  static CardLanguage? languageFrom(String? code) {
    if (code == null) return null;
    final lower = code.trim().toLowerCase();
    for (final l in CardLanguage.values) {
      if (l.cardTraderCode.toLowerCase() == lower) return l;
    }
    return switch (lower) {
      'ja' => CardLanguage.ja,
      'ko' => CardLanguage.ko,
      'zh' || 'zh-cn' || 'zhs' => CardLanguage.zhs,
      'zh-tw' || 'zht' => CardLanguage.zht,
      _ => CardLanguage.tryFromCode(lower),
    };
  }

  /// Prefisso di `user_data_field` dei product creati dall'app: serve a
  /// ritrovare l'id del product dopo un `bulk_create` asincrono.
  static const String userDataPrefix = 'mtgscanner:item:';

  static String userDataFor(int inventoryItemId) =>
      '$userDataPrefix$inventoryItemId';

  /// Id della riga d'inventario da un `user_data_field`, se è dell'app.
  static int? inventoryItemIdFrom(String? userData) {
    if (userData == null || !userData.startsWith(userDataPrefix)) return null;
    return int.tryParse(userData.substring(userDataPrefix.length));
  }

  /// Prefisso di `ListingResult.externalId` (e `Listing.externalId`) per un
  /// esito **incerto**: `bulk_create` potrebbe aver creato il product ma la
  /// conferma non è arrivata (timeout, rete, job ancora in corso). Segue
  /// l'uuid del job, se noto (`pending:<uuid>` oppure `pending:`).
  ///
  /// Un annuncio in questo stato si salva come `draft` (da verificare) e
  /// non viene mai ricreato alla cieca: alla pubblicazione successiva il
  /// client controlla il job e i propri product prima di ricrearlo.
  static const String pendingPrefix = 'pending:';

  static String pendingExternalId(String? jobUuid) =>
      '$pendingPrefix${jobUuid ?? ''}';

  static bool isPending(String? externalId) =>
      externalId != null && externalId.startsWith(pendingPrefix);

  /// Uuid del job di un id `pending:<uuid>`, `null` se non noto.
  static String? pendingJob(String? externalId) {
    if (!isPending(externalId)) return null;
    final uuid = externalId!.substring(pendingPrefix.length);
    return uuid.isEmpty ? null : uuid;
  }

  /// Importo in centesimi → numero in euro per i payload (`price`).
  ///
  /// L'API accetta il prezzo come numero decimale in euro (`"price":
  /// 62.58`): la conversione avviene solo qui, al confine con l'API.
  static num priceForPayload(Money m) =>
      m.cents % 100 == 0 ? m.cents ~/ 100 : m.cents / 100;
}
