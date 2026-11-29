// DTO delle risposte CardTrader API v2, letti in modo tollerante (campi
// mancanti o di tipo inatteso non fanno fallire il parsing dell'intera
// risposta). Gli importi arrivano come oggetto `{cents, currency}` oppure come
// `price_cents` + `price_currency`: entrambi diventano centesimi interi.

typedef Json = Map<String, Object?>;

int? _int(Object? v) => switch (v) {
  final int i => i,
  final num n => n.toInt(),
  final String s => int.tryParse(s),
  _ => null,
};

String? _str(Object? v) => switch (v) {
  null => null,
  final String s => s,
  final Object o => o.toString(),
};

bool? _bool(Object? v) => switch (v) {
  final bool b => b,
  'true' => true,
  'false' => false,
  _ => null,
};

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

Json _map(Object? v) => v is Map ? v.cast<String, Object?>() : const {};

List<Json> _list(Object? v) => v is List
    ? [
        for (final e in v)
          if (e is Map) e.cast<String, Object?>(),
      ]
    : const [];

/// Prezzo in centesimi da `{cents: 150, currency: "EUR"}` o da un campo
/// `<prefix>_cents`.
({int cents, String currency})? _price(Json json, String key) {
  final obj = json[key];
  if (obj is Map) {
    final cents = _int(obj['cents']);
    if (cents != null) {
      return (cents: cents, currency: _str(obj['currency']) ?? 'EUR');
    }
  }
  final cents = _int(json['${key}_cents']);
  if (cents != null) {
    return (cents: cents, currency: _str(json['${key}_currency']) ?? 'EUR');
  }
  return null;
}

/// Risposta di `GET /info` (oggetto "App" del token).
class CtInfo {
  const CtInfo({
    required this.appId,
    required this.appName,
    this.userId,
    this.username,
    this.email,
  });

  factory CtInfo.fromJson(Json json) {
    final user = _map(json['user']);
    return CtInfo(
      appId: _int(json['id']) ?? 0,
      appName: _str(json['name']) ?? '',
      userId: _int(json['user_id']) ?? _int(user['id']),
      username: _str(json['username']) ?? _str(user['username']),
      email: _str(json['email']) ?? _str(user['email']),
    );
  }

  final int appId;
  final String appName;
  final int? userId;
  final String? username;
  final String? email;
  // `shared_secret` (segreto dei webhook) viene volutamente ignorato.
}

class CtExpansion {
  const CtExpansion({
    required this.id,
    required this.gameId,
    required this.code,
    required this.name,
  });

  factory CtExpansion.fromJson(Json json) => CtExpansion(
    id: _int(json['id']) ?? 0,
    gameId: _int(json['game_id']) ?? 0,
    code: _str(json['code']) ?? '',
    name: _str(json['name']) ?? _str(json['name_en']) ?? '',
  );

  final int id;
  final int gameId;
  final String code;
  final String name;
}

/// Proprietà modificabile di un blueprint (`editable_properties`).
class CtEditableProperty {
  const CtEditableProperty({required this.name, required this.possibleValues});

  factory CtEditableProperty.fromJson(Json json) => CtEditableProperty(
    name: _str(json['name']) ?? '',
    possibleValues: [
      if (json['possible_values'] case final List<Object?> values)
        for (final v in values)
          if (v != null) v.toString(),
    ],
  );

  final String name;
  final List<String> possibleValues;
}

class CtBlueprint {
  const CtBlueprint({
    required this.id,
    required this.name,
    required this.expansionId,
    this.gameId,
    this.categoryId,
    this.scryfallId,
    this.collectorNumber,
    this.cardMarketIds = const [],
    this.editableProperties = const [],
  });

  factory CtBlueprint.fromJson(Json json) => CtBlueprint(
    id: _int(json['id']) ?? 0,
    name: _str(json['name']) ?? '',
    expansionId: _int(json['expansion_id']) ?? 0,
    gameId: _int(json['game_id']),
    categoryId: _int(json['category_id']),
    scryfallId: _str(json['scryfall_id']),
    collectorNumber: _str(_map(json['fixed_properties'])['collector_number']),
    cardMarketIds: [
      if (json['card_market_ids'] case final List<Object?> ids)
        for (final i in ids)
          if (_int(i) case final int v) v,
    ],
    editableProperties: [
      for (final p in _list(json['editable_properties']))
        CtEditableProperty.fromJson(p),
    ],
  );

  final int id;
  final String name;
  final int expansionId;
  final int? gameId;
  final int? categoryId;
  final String? scryfallId;
  final String? collectorNumber;
  final List<int> cardMarketIds;
  final List<CtEditableProperty> editableProperties;

  /// Valori ammessi per una proprietà, `null` se il blueprint non la elenca.
  List<String>? possibleValues(String property) {
    for (final p in editableProperties) {
      if (p.name == property) return p.possibleValues;
    }
    return null;
  }
}

/// Product in vendita sul marketplace (`GET /marketplace/products`).
class CtMarketplaceProduct {
  const CtMarketplaceProduct({
    required this.id,
    required this.blueprintId,
    required this.priceCents,
    required this.currency,
    required this.quantity,
    this.condition,
    this.language,
    this.foil,
    this.signed = false,
    this.altered = false,
    this.graded = false,
  });

  /// `null` se il product non ha un prezzo leggibile.
  static CtMarketplaceProduct? tryParse(Json json) {
    final price = _price(json, 'price');
    if (price == null) return null;
    final props = _map(json['properties_hash']);
    return CtMarketplaceProduct(
      id: _int(json['id']) ?? 0,
      blueprintId: _int(json['blueprint_id']) ?? 0,
      priceCents: price.cents,
      currency: price.currency,
      quantity: _int(json['quantity']) ?? 1,
      condition: _str(props['condition']),
      language: _str(props['mtg_language']),
      foil: _bool(props['mtg_foil']),
      signed: _bool(props['signed']) ?? false,
      altered: _bool(props['altered']) ?? false,
      graded: _bool(json['graded']) ?? false,
    );
  }

  final int id;
  final int blueprintId;
  final int priceCents;
  final String currency;
  final int quantity;
  final String? condition;
  final String? language;
  final bool? foil;
  final bool signed;
  final bool altered;
  final bool graded;
}

/// Product del proprio inventario CardTrader (`GET /products/export`).
class CtProduct {
  const CtProduct({
    required this.id,
    required this.blueprintId,
    required this.quantity,
    this.priceCents,
    this.condition,
    this.language,
    this.foil,
    this.userDataField,
  });

  factory CtProduct.fromJson(Json json) {
    final props = _map(json['properties_hash'] ?? json['properties']);
    return CtProduct(
      id: _int(json['id']) ?? 0,
      blueprintId: _int(json['blueprint_id']) ?? 0,
      quantity: _int(json['quantity']) ?? 0,
      priceCents: _price(json, 'price')?.cents,
      condition: _str(props['condition']),
      language: _str(props['mtg_language']),
      foil: _bool(props['mtg_foil']),
      userDataField: _str(json['user_data_field']),
    );
  }

  final int id;
  final int blueprintId;
  final int quantity;
  final int? priceCents;
  final String? condition;
  final String? language;
  final bool? foil;
  final String? userDataField;
}

/// Stato di un job asincrono (`GET /jobs/:uuid`).
class CtJob {
  const CtJob({required this.uuid, required this.state, this.message});

  factory CtJob.fromJson(Json json) => CtJob(
    uuid: _str(json['uuid']) ?? _str(json['job']) ?? '',
    state: _str(json['state']) ?? 'pending',
    message: _str(_map(json['extra'])['message']) ?? _str(json['message']),
  );

  final String uuid;

  /// `pending`, `running`, `completed`, `unprocessable`.
  final String state;
  final String? message;

  bool get isCompleted => state == 'completed';
  bool get isFailed => state == 'unprocessable';
  bool get isFinished => isCompleted || isFailed;
}

class CtOrderItem {
  const CtOrderItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.productId,
    this.blueprintId,
    this.scryfallId,
    this.priceCents,
    this.userDataField,
  });

  factory CtOrderItem.fromJson(Json json) => CtOrderItem(
    id: _int(json['id']) ?? 0,
    name: _str(json['name']) ?? '',
    quantity: _int(json['quantity']) ?? 1,
    productId: _int(json['product_id']),
    blueprintId: _int(json['blueprint_id']),
    scryfallId: _str(json['scryfall_id']),
    priceCents:
        _price(json, 'seller_price')?.cents ??
        _price(json, 'price')?.cents ??
        _price(json, 'buyer_price')?.cents,
    userDataField: _str(json['user_data_field']),
  );

  final int id;
  final String name;
  final int quantity;
  final int? productId;
  final int? blueprintId;
  final String? scryfallId;
  final int? priceCents;
  final String? userDataField;
}

class CtOrder {
  const CtOrder({
    required this.id,
    required this.state,
    this.code,
    this.orderAs,
    this.createdAt,
    this.paidAt,
    this.updatedAt,
    this.items = const [],
  });

  factory CtOrder.fromJson(Json json) => CtOrder(
    id: _int(json['id']) ?? 0,
    code: _str(json['code']),
    state: _str(json['state']) ?? '',
    orderAs: _str(json['order_as']),
    createdAt: _date(json['created_at']),
    paidAt: _date(json['paid_at']),
    updatedAt: _date(json['updated_at']),
    items: [
      for (final i in _list(json['order_items'])) CtOrderItem.fromJson(i),
    ],
  );

  final int id;
  final String? code;

  /// `hub_pending`, `paid`, `sent`, `arrived`, `done`, `request_for_cancel`,
  /// `canceled`, `lost`.
  final String state;
  final String? orderAs;
  final DateTime? createdAt;
  final DateTime? paidAt;
  final DateTime? updatedAt;
  final List<CtOrderItem> items;

  /// Data della vendita: pagamento, poi creazione, poi aggiornamento.
  DateTime? get soldAt => paidAt ?? createdAt ?? updatedAt;

  /// Stati in cui la merce non è (più) venduta. `request_for_cancel` conta
  /// come vendita: la copia resta impegnata finché l'annullamento non è
  /// confermato, e un ordine escluso ora non verrebbe più riletto se la
  /// richiesta venisse respinta (la finestra del polling va avanti).
  static const Set<String> notSoldStates = {'canceled', 'cancelled'};

  bool get isSale => !notSoldStates.contains(state);
}
