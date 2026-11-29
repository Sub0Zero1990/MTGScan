// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedCardsTable extends CachedCards
    with TableInfo<$CachedCardsTable, CachedCardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scryfallIdMeta = const VerificationMeta(
    'scryfallId',
  );
  @override
  late final GeneratedColumn<String> scryfallId = GeneratedColumn<String>(
    'scryfall_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _oracleIdMeta = const VerificationMeta(
    'oracleId',
  );
  @override
  late final GeneratedColumn<String> oracleId = GeneratedColumn<String>(
    'oracle_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oracleNameMeta = const VerificationMeta(
    'oracleName',
  );
  @override
  late final GeneratedColumn<String> oracleName = GeneratedColumn<String>(
    'oracle_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _printedNameMeta = const VerificationMeta(
    'printedName',
  );
  @override
  late final GeneratedColumn<String> printedName = GeneratedColumn<String>(
    'printed_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setCodeMeta = const VerificationMeta(
    'setCode',
  );
  @override
  late final GeneratedColumn<String> setCode = GeneratedColumn<String>(
    'set_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setNameMeta = const VerificationMeta(
    'setName',
  );
  @override
  late final GeneratedColumn<String> setName = GeneratedColumn<String>(
    'set_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _collectorNumberMeta = const VerificationMeta(
    'collectorNumber',
  );
  @override
  late final GeneratedColumn<String> collectorNumber = GeneratedColumn<String>(
    'collector_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardLanguage, String> lang =
      GeneratedColumn<String>(
        'lang',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardLanguage>($CachedCardsTable.$converterlang);
  @override
  late final GeneratedColumnWithTypeConverter<Rarity, String> rarity =
      GeneratedColumn<String>(
        'rarity',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Rarity>($CachedCardsTable.$converterrarity);
  @override
  late final GeneratedColumnWithTypeConverter<List<MtgColor>, String> colors =
      GeneratedColumn<String>(
        'colors',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      ).withConverter<List<MtgColor>>($CachedCardsTable.$convertercolors);
  @override
  late final GeneratedColumnWithTypeConverter<List<MtgColor>, String>
  colorIdentity = GeneratedColumn<String>(
    'color_identity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  ).withConverter<List<MtgColor>>($CachedCardsTable.$convertercolorIdentity);
  static const VerificationMeta _typeLineMeta = const VerificationMeta(
    'typeLine',
  );
  @override
  late final GeneratedColumn<String> typeLine = GeneratedColumn<String>(
    'type_line',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manaCostMeta = const VerificationMeta(
    'manaCost',
  );
  @override
  late final GeneratedColumn<String> manaCost = GeneratedColumn<String>(
    'mana_cost',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cmcMeta = const VerificationMeta('cmc');
  @override
  late final GeneratedColumn<double> cmc = GeneratedColumn<double>(
    'cmc',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cardmarketIdMeta = const VerificationMeta(
    'cardmarketId',
  );
  @override
  late final GeneratedColumn<int> cardmarketId = GeneratedColumn<int>(
    'cardmarket_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gameChangerMeta = const VerificationMeta(
    'gameChanger',
  );
  @override
  late final GeneratedColumn<bool> gameChanger = GeneratedColumn<bool>(
    'game_changer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("game_changer" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _imageSmallMeta = const VerificationMeta(
    'imageSmall',
  );
  @override
  late final GeneratedColumn<String> imageSmall = GeneratedColumn<String>(
    'image_small',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageNormalMeta = const VerificationMeta(
    'imageNormal',
  );
  @override
  late final GeneratedColumn<String> imageNormal = GeneratedColumn<String>(
    'image_normal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageArtCropMeta = const VerificationMeta(
    'imageArtCrop',
  );
  @override
  late final GeneratedColumn<String> imageArtCrop = GeneratedColumn<String>(
    'image_art_crop',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> priceEur =
      GeneratedColumn<int>(
        'price_eur',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CachedCardsTable.$converterpriceEurn);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> priceEurFoil =
      GeneratedColumn<int>(
        'price_eur_foil',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CachedCardsTable.$converterpriceEurFoiln);
  static const VerificationMeta _hasNonFoilMeta = const VerificationMeta(
    'hasNonFoil',
  );
  @override
  late final GeneratedColumn<bool> hasNonFoil = GeneratedColumn<bool>(
    'has_non_foil',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_non_foil" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hasFoilMeta = const VerificationMeta(
    'hasFoil',
  );
  @override
  late final GeneratedColumn<bool> hasFoil = GeneratedColumn<bool>(
    'has_foil',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_foil" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, String>, String>
  legalities = GeneratedColumn<String>(
    'legalities',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  ).withConverter<Map<String, String>>($CachedCardsTable.$converterlegalities);
  static const VerificationMeta _releasedAtMeta = const VerificationMeta(
    'releasedAt',
  );
  @override
  late final GeneratedColumn<DateTime> releasedAt = GeneratedColumn<DateTime>(
    'released_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawJsonMeta = const VerificationMeta(
    'rawJson',
  );
  @override
  late final GeneratedColumn<String> rawJson = GeneratedColumn<String>(
    'raw_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    scryfallId,
    oracleId,
    oracleName,
    printedName,
    setCode,
    setName,
    collectorNumber,
    lang,
    rarity,
    colors,
    colorIdentity,
    typeLine,
    manaCost,
    cmc,
    cardmarketId,
    gameChanger,
    imageSmall,
    imageNormal,
    imageArtCrop,
    priceEur,
    priceEurFoil,
    hasNonFoil,
    hasFoil,
    legalities,
    releasedAt,
    rawJson,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedCardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scryfall_id')) {
      context.handle(
        _scryfallIdMeta,
        scryfallId.isAcceptableOrUnknown(data['scryfall_id']!, _scryfallIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scryfallIdMeta);
    }
    if (data.containsKey('oracle_id')) {
      context.handle(
        _oracleIdMeta,
        oracleId.isAcceptableOrUnknown(data['oracle_id']!, _oracleIdMeta),
      );
    }
    if (data.containsKey('oracle_name')) {
      context.handle(
        _oracleNameMeta,
        oracleName.isAcceptableOrUnknown(data['oracle_name']!, _oracleNameMeta),
      );
    } else if (isInserting) {
      context.missing(_oracleNameMeta);
    }
    if (data.containsKey('printed_name')) {
      context.handle(
        _printedNameMeta,
        printedName.isAcceptableOrUnknown(
          data['printed_name']!,
          _printedNameMeta,
        ),
      );
    }
    if (data.containsKey('set_code')) {
      context.handle(
        _setCodeMeta,
        setCode.isAcceptableOrUnknown(data['set_code']!, _setCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_setCodeMeta);
    }
    if (data.containsKey('set_name')) {
      context.handle(
        _setNameMeta,
        setName.isAcceptableOrUnknown(data['set_name']!, _setNameMeta),
      );
    } else if (isInserting) {
      context.missing(_setNameMeta);
    }
    if (data.containsKey('collector_number')) {
      context.handle(
        _collectorNumberMeta,
        collectorNumber.isAcceptableOrUnknown(
          data['collector_number']!,
          _collectorNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectorNumberMeta);
    }
    if (data.containsKey('type_line')) {
      context.handle(
        _typeLineMeta,
        typeLine.isAcceptableOrUnknown(data['type_line']!, _typeLineMeta),
      );
    }
    if (data.containsKey('mana_cost')) {
      context.handle(
        _manaCostMeta,
        manaCost.isAcceptableOrUnknown(data['mana_cost']!, _manaCostMeta),
      );
    }
    if (data.containsKey('cmc')) {
      context.handle(
        _cmcMeta,
        cmc.isAcceptableOrUnknown(data['cmc']!, _cmcMeta),
      );
    }
    if (data.containsKey('cardmarket_id')) {
      context.handle(
        _cardmarketIdMeta,
        cardmarketId.isAcceptableOrUnknown(
          data['cardmarket_id']!,
          _cardmarketIdMeta,
        ),
      );
    }
    if (data.containsKey('game_changer')) {
      context.handle(
        _gameChangerMeta,
        gameChanger.isAcceptableOrUnknown(
          data['game_changer']!,
          _gameChangerMeta,
        ),
      );
    }
    if (data.containsKey('image_small')) {
      context.handle(
        _imageSmallMeta,
        imageSmall.isAcceptableOrUnknown(data['image_small']!, _imageSmallMeta),
      );
    }
    if (data.containsKey('image_normal')) {
      context.handle(
        _imageNormalMeta,
        imageNormal.isAcceptableOrUnknown(
          data['image_normal']!,
          _imageNormalMeta,
        ),
      );
    }
    if (data.containsKey('image_art_crop')) {
      context.handle(
        _imageArtCropMeta,
        imageArtCrop.isAcceptableOrUnknown(
          data['image_art_crop']!,
          _imageArtCropMeta,
        ),
      );
    }
    if (data.containsKey('has_non_foil')) {
      context.handle(
        _hasNonFoilMeta,
        hasNonFoil.isAcceptableOrUnknown(
          data['has_non_foil']!,
          _hasNonFoilMeta,
        ),
      );
    }
    if (data.containsKey('has_foil')) {
      context.handle(
        _hasFoilMeta,
        hasFoil.isAcceptableOrUnknown(data['has_foil']!, _hasFoilMeta),
      );
    }
    if (data.containsKey('released_at')) {
      context.handle(
        _releasedAtMeta,
        releasedAt.isAcceptableOrUnknown(data['released_at']!, _releasedAtMeta),
      );
    }
    if (data.containsKey('raw_json')) {
      context.handle(
        _rawJsonMeta,
        rawJson.isAcceptableOrUnknown(data['raw_json']!, _rawJsonMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scryfallId};
  @override
  CachedCardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedCardRow(
      scryfallId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scryfall_id'],
      )!,
      oracleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oracle_id'],
      ),
      oracleName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oracle_name'],
      )!,
      printedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}printed_name'],
      ),
      setCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_code'],
      )!,
      setName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_name'],
      )!,
      collectorNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collector_number'],
      )!,
      lang: $CachedCardsTable.$converterlang.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}lang'],
        )!,
      ),
      rarity: $CachedCardsTable.$converterrarity.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rarity'],
        )!,
      ),
      colors: $CachedCardsTable.$convertercolors.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}colors'],
        )!,
      ),
      colorIdentity: $CachedCardsTable.$convertercolorIdentity.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}color_identity'],
        )!,
      ),
      typeLine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_line'],
      ),
      manaCost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mana_cost'],
      ),
      cmc: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cmc'],
      )!,
      cardmarketId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cardmarket_id'],
      ),
      gameChanger: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}game_changer'],
      )!,
      imageSmall: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_small'],
      ),
      imageNormal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_normal'],
      ),
      imageArtCrop: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_art_crop'],
      ),
      priceEur: $CachedCardsTable.$converterpriceEurn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}price_eur'],
        ),
      ),
      priceEurFoil: $CachedCardsTable.$converterpriceEurFoiln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}price_eur_foil'],
        ),
      ),
      hasNonFoil: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_non_foil'],
      )!,
      hasFoil: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_foil'],
      )!,
      legalities: $CachedCardsTable.$converterlegalities.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}legalities'],
        )!,
      ),
      releasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}released_at'],
      ),
      rawJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_json'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CachedCardsTable createAlias(String alias) {
    return $CachedCardsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardLanguage, String, String> $converterlang =
      const EnumNameConverter<CardLanguage>(CardLanguage.values);
  static JsonTypeConverter2<Rarity, String, String> $converterrarity =
      const EnumNameConverter<Rarity>(Rarity.values);
  static TypeConverter<List<MtgColor>, String> $convertercolors =
      const MtgColorsConverter();
  static TypeConverter<List<MtgColor>, String> $convertercolorIdentity =
      const MtgColorsConverter();
  static TypeConverter<Money, int> $converterpriceEur = const MoneyConverter();
  static TypeConverter<Money?, int?> $converterpriceEurn =
      NullAwareTypeConverter.wrap($converterpriceEur);
  static TypeConverter<Money, int> $converterpriceEurFoil =
      const MoneyConverter();
  static TypeConverter<Money?, int?> $converterpriceEurFoiln =
      NullAwareTypeConverter.wrap($converterpriceEurFoil);
  static TypeConverter<Map<String, String>, String> $converterlegalities =
      const StringMapConverter();
}

class CachedCardRow extends DataClass implements Insertable<CachedCardRow> {
  final String scryfallId;
  final String? oracleId;
  final String oracleName;
  final String? printedName;
  final String setCode;
  final String setName;
  final String collectorNumber;
  final CardLanguage lang;
  final Rarity rarity;
  final List<MtgColor> colors;
  final List<MtgColor> colorIdentity;
  final String? typeLine;
  final String? manaCost;
  final double cmc;
  final int? cardmarketId;
  final bool gameChanger;
  final String? imageSmall;
  final String? imageNormal;
  final String? imageArtCrop;
  final Money? priceEur;
  final Money? priceEurFoil;
  final bool hasNonFoil;
  final bool hasFoil;
  final Map<String, String> legalities;
  final DateTime? releasedAt;

  /// JSON Scryfall originale (facoltativo, per debug/remapping).
  final String? rawJson;
  final DateTime fetchedAt;
  const CachedCardRow({
    required this.scryfallId,
    this.oracleId,
    required this.oracleName,
    this.printedName,
    required this.setCode,
    required this.setName,
    required this.collectorNumber,
    required this.lang,
    required this.rarity,
    required this.colors,
    required this.colorIdentity,
    this.typeLine,
    this.manaCost,
    required this.cmc,
    this.cardmarketId,
    required this.gameChanger,
    this.imageSmall,
    this.imageNormal,
    this.imageArtCrop,
    this.priceEur,
    this.priceEurFoil,
    required this.hasNonFoil,
    required this.hasFoil,
    required this.legalities,
    this.releasedAt,
    this.rawJson,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scryfall_id'] = Variable<String>(scryfallId);
    if (!nullToAbsent || oracleId != null) {
      map['oracle_id'] = Variable<String>(oracleId);
    }
    map['oracle_name'] = Variable<String>(oracleName);
    if (!nullToAbsent || printedName != null) {
      map['printed_name'] = Variable<String>(printedName);
    }
    map['set_code'] = Variable<String>(setCode);
    map['set_name'] = Variable<String>(setName);
    map['collector_number'] = Variable<String>(collectorNumber);
    {
      map['lang'] = Variable<String>(
        $CachedCardsTable.$converterlang.toSql(lang),
      );
    }
    {
      map['rarity'] = Variable<String>(
        $CachedCardsTable.$converterrarity.toSql(rarity),
      );
    }
    {
      map['colors'] = Variable<String>(
        $CachedCardsTable.$convertercolors.toSql(colors),
      );
    }
    {
      map['color_identity'] = Variable<String>(
        $CachedCardsTable.$convertercolorIdentity.toSql(colorIdentity),
      );
    }
    if (!nullToAbsent || typeLine != null) {
      map['type_line'] = Variable<String>(typeLine);
    }
    if (!nullToAbsent || manaCost != null) {
      map['mana_cost'] = Variable<String>(manaCost);
    }
    map['cmc'] = Variable<double>(cmc);
    if (!nullToAbsent || cardmarketId != null) {
      map['cardmarket_id'] = Variable<int>(cardmarketId);
    }
    map['game_changer'] = Variable<bool>(gameChanger);
    if (!nullToAbsent || imageSmall != null) {
      map['image_small'] = Variable<String>(imageSmall);
    }
    if (!nullToAbsent || imageNormal != null) {
      map['image_normal'] = Variable<String>(imageNormal);
    }
    if (!nullToAbsent || imageArtCrop != null) {
      map['image_art_crop'] = Variable<String>(imageArtCrop);
    }
    if (!nullToAbsent || priceEur != null) {
      map['price_eur'] = Variable<int>(
        $CachedCardsTable.$converterpriceEurn.toSql(priceEur),
      );
    }
    if (!nullToAbsent || priceEurFoil != null) {
      map['price_eur_foil'] = Variable<int>(
        $CachedCardsTable.$converterpriceEurFoiln.toSql(priceEurFoil),
      );
    }
    map['has_non_foil'] = Variable<bool>(hasNonFoil);
    map['has_foil'] = Variable<bool>(hasFoil);
    {
      map['legalities'] = Variable<String>(
        $CachedCardsTable.$converterlegalities.toSql(legalities),
      );
    }
    if (!nullToAbsent || releasedAt != null) {
      map['released_at'] = Variable<DateTime>(releasedAt);
    }
    if (!nullToAbsent || rawJson != null) {
      map['raw_json'] = Variable<String>(rawJson);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CachedCardsCompanion toCompanion(bool nullToAbsent) {
    return CachedCardsCompanion(
      scryfallId: Value(scryfallId),
      oracleId: oracleId == null && nullToAbsent
          ? const Value.absent()
          : Value(oracleId),
      oracleName: Value(oracleName),
      printedName: printedName == null && nullToAbsent
          ? const Value.absent()
          : Value(printedName),
      setCode: Value(setCode),
      setName: Value(setName),
      collectorNumber: Value(collectorNumber),
      lang: Value(lang),
      rarity: Value(rarity),
      colors: Value(colors),
      colorIdentity: Value(colorIdentity),
      typeLine: typeLine == null && nullToAbsent
          ? const Value.absent()
          : Value(typeLine),
      manaCost: manaCost == null && nullToAbsent
          ? const Value.absent()
          : Value(manaCost),
      cmc: Value(cmc),
      cardmarketId: cardmarketId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardmarketId),
      gameChanger: Value(gameChanger),
      imageSmall: imageSmall == null && nullToAbsent
          ? const Value.absent()
          : Value(imageSmall),
      imageNormal: imageNormal == null && nullToAbsent
          ? const Value.absent()
          : Value(imageNormal),
      imageArtCrop: imageArtCrop == null && nullToAbsent
          ? const Value.absent()
          : Value(imageArtCrop),
      priceEur: priceEur == null && nullToAbsent
          ? const Value.absent()
          : Value(priceEur),
      priceEurFoil: priceEurFoil == null && nullToAbsent
          ? const Value.absent()
          : Value(priceEurFoil),
      hasNonFoil: Value(hasNonFoil),
      hasFoil: Value(hasFoil),
      legalities: Value(legalities),
      releasedAt: releasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(releasedAt),
      rawJson: rawJson == null && nullToAbsent
          ? const Value.absent()
          : Value(rawJson),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedCardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedCardRow(
      scryfallId: serializer.fromJson<String>(json['scryfallId']),
      oracleId: serializer.fromJson<String?>(json['oracleId']),
      oracleName: serializer.fromJson<String>(json['oracleName']),
      printedName: serializer.fromJson<String?>(json['printedName']),
      setCode: serializer.fromJson<String>(json['setCode']),
      setName: serializer.fromJson<String>(json['setName']),
      collectorNumber: serializer.fromJson<String>(json['collectorNumber']),
      lang: $CachedCardsTable.$converterlang.fromJson(
        serializer.fromJson<String>(json['lang']),
      ),
      rarity: $CachedCardsTable.$converterrarity.fromJson(
        serializer.fromJson<String>(json['rarity']),
      ),
      colors: serializer.fromJson<List<MtgColor>>(json['colors']),
      colorIdentity: serializer.fromJson<List<MtgColor>>(json['colorIdentity']),
      typeLine: serializer.fromJson<String?>(json['typeLine']),
      manaCost: serializer.fromJson<String?>(json['manaCost']),
      cmc: serializer.fromJson<double>(json['cmc']),
      cardmarketId: serializer.fromJson<int?>(json['cardmarketId']),
      gameChanger: serializer.fromJson<bool>(json['gameChanger']),
      imageSmall: serializer.fromJson<String?>(json['imageSmall']),
      imageNormal: serializer.fromJson<String?>(json['imageNormal']),
      imageArtCrop: serializer.fromJson<String?>(json['imageArtCrop']),
      priceEur: serializer.fromJson<Money?>(json['priceEur']),
      priceEurFoil: serializer.fromJson<Money?>(json['priceEurFoil']),
      hasNonFoil: serializer.fromJson<bool>(json['hasNonFoil']),
      hasFoil: serializer.fromJson<bool>(json['hasFoil']),
      legalities: serializer.fromJson<Map<String, String>>(json['legalities']),
      releasedAt: serializer.fromJson<DateTime?>(json['releasedAt']),
      rawJson: serializer.fromJson<String?>(json['rawJson']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scryfallId': serializer.toJson<String>(scryfallId),
      'oracleId': serializer.toJson<String?>(oracleId),
      'oracleName': serializer.toJson<String>(oracleName),
      'printedName': serializer.toJson<String?>(printedName),
      'setCode': serializer.toJson<String>(setCode),
      'setName': serializer.toJson<String>(setName),
      'collectorNumber': serializer.toJson<String>(collectorNumber),
      'lang': serializer.toJson<String>(
        $CachedCardsTable.$converterlang.toJson(lang),
      ),
      'rarity': serializer.toJson<String>(
        $CachedCardsTable.$converterrarity.toJson(rarity),
      ),
      'colors': serializer.toJson<List<MtgColor>>(colors),
      'colorIdentity': serializer.toJson<List<MtgColor>>(colorIdentity),
      'typeLine': serializer.toJson<String?>(typeLine),
      'manaCost': serializer.toJson<String?>(manaCost),
      'cmc': serializer.toJson<double>(cmc),
      'cardmarketId': serializer.toJson<int?>(cardmarketId),
      'gameChanger': serializer.toJson<bool>(gameChanger),
      'imageSmall': serializer.toJson<String?>(imageSmall),
      'imageNormal': serializer.toJson<String?>(imageNormal),
      'imageArtCrop': serializer.toJson<String?>(imageArtCrop),
      'priceEur': serializer.toJson<Money?>(priceEur),
      'priceEurFoil': serializer.toJson<Money?>(priceEurFoil),
      'hasNonFoil': serializer.toJson<bool>(hasNonFoil),
      'hasFoil': serializer.toJson<bool>(hasFoil),
      'legalities': serializer.toJson<Map<String, String>>(legalities),
      'releasedAt': serializer.toJson<DateTime?>(releasedAt),
      'rawJson': serializer.toJson<String?>(rawJson),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedCardRow copyWith({
    String? scryfallId,
    Value<String?> oracleId = const Value.absent(),
    String? oracleName,
    Value<String?> printedName = const Value.absent(),
    String? setCode,
    String? setName,
    String? collectorNumber,
    CardLanguage? lang,
    Rarity? rarity,
    List<MtgColor>? colors,
    List<MtgColor>? colorIdentity,
    Value<String?> typeLine = const Value.absent(),
    Value<String?> manaCost = const Value.absent(),
    double? cmc,
    Value<int?> cardmarketId = const Value.absent(),
    bool? gameChanger,
    Value<String?> imageSmall = const Value.absent(),
    Value<String?> imageNormal = const Value.absent(),
    Value<String?> imageArtCrop = const Value.absent(),
    Value<Money?> priceEur = const Value.absent(),
    Value<Money?> priceEurFoil = const Value.absent(),
    bool? hasNonFoil,
    bool? hasFoil,
    Map<String, String>? legalities,
    Value<DateTime?> releasedAt = const Value.absent(),
    Value<String?> rawJson = const Value.absent(),
    DateTime? fetchedAt,
  }) => CachedCardRow(
    scryfallId: scryfallId ?? this.scryfallId,
    oracleId: oracleId.present ? oracleId.value : this.oracleId,
    oracleName: oracleName ?? this.oracleName,
    printedName: printedName.present ? printedName.value : this.printedName,
    setCode: setCode ?? this.setCode,
    setName: setName ?? this.setName,
    collectorNumber: collectorNumber ?? this.collectorNumber,
    lang: lang ?? this.lang,
    rarity: rarity ?? this.rarity,
    colors: colors ?? this.colors,
    colorIdentity: colorIdentity ?? this.colorIdentity,
    typeLine: typeLine.present ? typeLine.value : this.typeLine,
    manaCost: manaCost.present ? manaCost.value : this.manaCost,
    cmc: cmc ?? this.cmc,
    cardmarketId: cardmarketId.present ? cardmarketId.value : this.cardmarketId,
    gameChanger: gameChanger ?? this.gameChanger,
    imageSmall: imageSmall.present ? imageSmall.value : this.imageSmall,
    imageNormal: imageNormal.present ? imageNormal.value : this.imageNormal,
    imageArtCrop: imageArtCrop.present ? imageArtCrop.value : this.imageArtCrop,
    priceEur: priceEur.present ? priceEur.value : this.priceEur,
    priceEurFoil: priceEurFoil.present ? priceEurFoil.value : this.priceEurFoil,
    hasNonFoil: hasNonFoil ?? this.hasNonFoil,
    hasFoil: hasFoil ?? this.hasFoil,
    legalities: legalities ?? this.legalities,
    releasedAt: releasedAt.present ? releasedAt.value : this.releasedAt,
    rawJson: rawJson.present ? rawJson.value : this.rawJson,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CachedCardRow copyWithCompanion(CachedCardsCompanion data) {
    return CachedCardRow(
      scryfallId: data.scryfallId.present
          ? data.scryfallId.value
          : this.scryfallId,
      oracleId: data.oracleId.present ? data.oracleId.value : this.oracleId,
      oracleName: data.oracleName.present
          ? data.oracleName.value
          : this.oracleName,
      printedName: data.printedName.present
          ? data.printedName.value
          : this.printedName,
      setCode: data.setCode.present ? data.setCode.value : this.setCode,
      setName: data.setName.present ? data.setName.value : this.setName,
      collectorNumber: data.collectorNumber.present
          ? data.collectorNumber.value
          : this.collectorNumber,
      lang: data.lang.present ? data.lang.value : this.lang,
      rarity: data.rarity.present ? data.rarity.value : this.rarity,
      colors: data.colors.present ? data.colors.value : this.colors,
      colorIdentity: data.colorIdentity.present
          ? data.colorIdentity.value
          : this.colorIdentity,
      typeLine: data.typeLine.present ? data.typeLine.value : this.typeLine,
      manaCost: data.manaCost.present ? data.manaCost.value : this.manaCost,
      cmc: data.cmc.present ? data.cmc.value : this.cmc,
      cardmarketId: data.cardmarketId.present
          ? data.cardmarketId.value
          : this.cardmarketId,
      gameChanger: data.gameChanger.present
          ? data.gameChanger.value
          : this.gameChanger,
      imageSmall: data.imageSmall.present
          ? data.imageSmall.value
          : this.imageSmall,
      imageNormal: data.imageNormal.present
          ? data.imageNormal.value
          : this.imageNormal,
      imageArtCrop: data.imageArtCrop.present
          ? data.imageArtCrop.value
          : this.imageArtCrop,
      priceEur: data.priceEur.present ? data.priceEur.value : this.priceEur,
      priceEurFoil: data.priceEurFoil.present
          ? data.priceEurFoil.value
          : this.priceEurFoil,
      hasNonFoil: data.hasNonFoil.present
          ? data.hasNonFoil.value
          : this.hasNonFoil,
      hasFoil: data.hasFoil.present ? data.hasFoil.value : this.hasFoil,
      legalities: data.legalities.present
          ? data.legalities.value
          : this.legalities,
      releasedAt: data.releasedAt.present
          ? data.releasedAt.value
          : this.releasedAt,
      rawJson: data.rawJson.present ? data.rawJson.value : this.rawJson,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedCardRow(')
          ..write('scryfallId: $scryfallId, ')
          ..write('oracleId: $oracleId, ')
          ..write('oracleName: $oracleName, ')
          ..write('printedName: $printedName, ')
          ..write('setCode: $setCode, ')
          ..write('setName: $setName, ')
          ..write('collectorNumber: $collectorNumber, ')
          ..write('lang: $lang, ')
          ..write('rarity: $rarity, ')
          ..write('colors: $colors, ')
          ..write('colorIdentity: $colorIdentity, ')
          ..write('typeLine: $typeLine, ')
          ..write('manaCost: $manaCost, ')
          ..write('cmc: $cmc, ')
          ..write('cardmarketId: $cardmarketId, ')
          ..write('gameChanger: $gameChanger, ')
          ..write('imageSmall: $imageSmall, ')
          ..write('imageNormal: $imageNormal, ')
          ..write('imageArtCrop: $imageArtCrop, ')
          ..write('priceEur: $priceEur, ')
          ..write('priceEurFoil: $priceEurFoil, ')
          ..write('hasNonFoil: $hasNonFoil, ')
          ..write('hasFoil: $hasFoil, ')
          ..write('legalities: $legalities, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('rawJson: $rawJson, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    scryfallId,
    oracleId,
    oracleName,
    printedName,
    setCode,
    setName,
    collectorNumber,
    lang,
    rarity,
    colors,
    colorIdentity,
    typeLine,
    manaCost,
    cmc,
    cardmarketId,
    gameChanger,
    imageSmall,
    imageNormal,
    imageArtCrop,
    priceEur,
    priceEurFoil,
    hasNonFoil,
    hasFoil,
    legalities,
    releasedAt,
    rawJson,
    fetchedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedCardRow &&
          other.scryfallId == this.scryfallId &&
          other.oracleId == this.oracleId &&
          other.oracleName == this.oracleName &&
          other.printedName == this.printedName &&
          other.setCode == this.setCode &&
          other.setName == this.setName &&
          other.collectorNumber == this.collectorNumber &&
          other.lang == this.lang &&
          other.rarity == this.rarity &&
          other.colors == this.colors &&
          other.colorIdentity == this.colorIdentity &&
          other.typeLine == this.typeLine &&
          other.manaCost == this.manaCost &&
          other.cmc == this.cmc &&
          other.cardmarketId == this.cardmarketId &&
          other.gameChanger == this.gameChanger &&
          other.imageSmall == this.imageSmall &&
          other.imageNormal == this.imageNormal &&
          other.imageArtCrop == this.imageArtCrop &&
          other.priceEur == this.priceEur &&
          other.priceEurFoil == this.priceEurFoil &&
          other.hasNonFoil == this.hasNonFoil &&
          other.hasFoil == this.hasFoil &&
          other.legalities == this.legalities &&
          other.releasedAt == this.releasedAt &&
          other.rawJson == this.rawJson &&
          other.fetchedAt == this.fetchedAt);
}

class CachedCardsCompanion extends UpdateCompanion<CachedCardRow> {
  final Value<String> scryfallId;
  final Value<String?> oracleId;
  final Value<String> oracleName;
  final Value<String?> printedName;
  final Value<String> setCode;
  final Value<String> setName;
  final Value<String> collectorNumber;
  final Value<CardLanguage> lang;
  final Value<Rarity> rarity;
  final Value<List<MtgColor>> colors;
  final Value<List<MtgColor>> colorIdentity;
  final Value<String?> typeLine;
  final Value<String?> manaCost;
  final Value<double> cmc;
  final Value<int?> cardmarketId;
  final Value<bool> gameChanger;
  final Value<String?> imageSmall;
  final Value<String?> imageNormal;
  final Value<String?> imageArtCrop;
  final Value<Money?> priceEur;
  final Value<Money?> priceEurFoil;
  final Value<bool> hasNonFoil;
  final Value<bool> hasFoil;
  final Value<Map<String, String>> legalities;
  final Value<DateTime?> releasedAt;
  final Value<String?> rawJson;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedCardsCompanion({
    this.scryfallId = const Value.absent(),
    this.oracleId = const Value.absent(),
    this.oracleName = const Value.absent(),
    this.printedName = const Value.absent(),
    this.setCode = const Value.absent(),
    this.setName = const Value.absent(),
    this.collectorNumber = const Value.absent(),
    this.lang = const Value.absent(),
    this.rarity = const Value.absent(),
    this.colors = const Value.absent(),
    this.colorIdentity = const Value.absent(),
    this.typeLine = const Value.absent(),
    this.manaCost = const Value.absent(),
    this.cmc = const Value.absent(),
    this.cardmarketId = const Value.absent(),
    this.gameChanger = const Value.absent(),
    this.imageSmall = const Value.absent(),
    this.imageNormal = const Value.absent(),
    this.imageArtCrop = const Value.absent(),
    this.priceEur = const Value.absent(),
    this.priceEurFoil = const Value.absent(),
    this.hasNonFoil = const Value.absent(),
    this.hasFoil = const Value.absent(),
    this.legalities = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.rawJson = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedCardsCompanion.insert({
    required String scryfallId,
    this.oracleId = const Value.absent(),
    required String oracleName,
    this.printedName = const Value.absent(),
    required String setCode,
    required String setName,
    required String collectorNumber,
    required CardLanguage lang,
    required Rarity rarity,
    this.colors = const Value.absent(),
    this.colorIdentity = const Value.absent(),
    this.typeLine = const Value.absent(),
    this.manaCost = const Value.absent(),
    this.cmc = const Value.absent(),
    this.cardmarketId = const Value.absent(),
    this.gameChanger = const Value.absent(),
    this.imageSmall = const Value.absent(),
    this.imageNormal = const Value.absent(),
    this.imageArtCrop = const Value.absent(),
    this.priceEur = const Value.absent(),
    this.priceEurFoil = const Value.absent(),
    this.hasNonFoil = const Value.absent(),
    this.hasFoil = const Value.absent(),
    this.legalities = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.rawJson = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : scryfallId = Value(scryfallId),
       oracleName = Value(oracleName),
       setCode = Value(setCode),
       setName = Value(setName),
       collectorNumber = Value(collectorNumber),
       lang = Value(lang),
       rarity = Value(rarity),
       fetchedAt = Value(fetchedAt);
  static Insertable<CachedCardRow> custom({
    Expression<String>? scryfallId,
    Expression<String>? oracleId,
    Expression<String>? oracleName,
    Expression<String>? printedName,
    Expression<String>? setCode,
    Expression<String>? setName,
    Expression<String>? collectorNumber,
    Expression<String>? lang,
    Expression<String>? rarity,
    Expression<String>? colors,
    Expression<String>? colorIdentity,
    Expression<String>? typeLine,
    Expression<String>? manaCost,
    Expression<double>? cmc,
    Expression<int>? cardmarketId,
    Expression<bool>? gameChanger,
    Expression<String>? imageSmall,
    Expression<String>? imageNormal,
    Expression<String>? imageArtCrop,
    Expression<int>? priceEur,
    Expression<int>? priceEurFoil,
    Expression<bool>? hasNonFoil,
    Expression<bool>? hasFoil,
    Expression<String>? legalities,
    Expression<DateTime>? releasedAt,
    Expression<String>? rawJson,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scryfallId != null) 'scryfall_id': scryfallId,
      if (oracleId != null) 'oracle_id': oracleId,
      if (oracleName != null) 'oracle_name': oracleName,
      if (printedName != null) 'printed_name': printedName,
      if (setCode != null) 'set_code': setCode,
      if (setName != null) 'set_name': setName,
      if (collectorNumber != null) 'collector_number': collectorNumber,
      if (lang != null) 'lang': lang,
      if (rarity != null) 'rarity': rarity,
      if (colors != null) 'colors': colors,
      if (colorIdentity != null) 'color_identity': colorIdentity,
      if (typeLine != null) 'type_line': typeLine,
      if (manaCost != null) 'mana_cost': manaCost,
      if (cmc != null) 'cmc': cmc,
      if (cardmarketId != null) 'cardmarket_id': cardmarketId,
      if (gameChanger != null) 'game_changer': gameChanger,
      if (imageSmall != null) 'image_small': imageSmall,
      if (imageNormal != null) 'image_normal': imageNormal,
      if (imageArtCrop != null) 'image_art_crop': imageArtCrop,
      if (priceEur != null) 'price_eur': priceEur,
      if (priceEurFoil != null) 'price_eur_foil': priceEurFoil,
      if (hasNonFoil != null) 'has_non_foil': hasNonFoil,
      if (hasFoil != null) 'has_foil': hasFoil,
      if (legalities != null) 'legalities': legalities,
      if (releasedAt != null) 'released_at': releasedAt,
      if (rawJson != null) 'raw_json': rawJson,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedCardsCompanion copyWith({
    Value<String>? scryfallId,
    Value<String?>? oracleId,
    Value<String>? oracleName,
    Value<String?>? printedName,
    Value<String>? setCode,
    Value<String>? setName,
    Value<String>? collectorNumber,
    Value<CardLanguage>? lang,
    Value<Rarity>? rarity,
    Value<List<MtgColor>>? colors,
    Value<List<MtgColor>>? colorIdentity,
    Value<String?>? typeLine,
    Value<String?>? manaCost,
    Value<double>? cmc,
    Value<int?>? cardmarketId,
    Value<bool>? gameChanger,
    Value<String?>? imageSmall,
    Value<String?>? imageNormal,
    Value<String?>? imageArtCrop,
    Value<Money?>? priceEur,
    Value<Money?>? priceEurFoil,
    Value<bool>? hasNonFoil,
    Value<bool>? hasFoil,
    Value<Map<String, String>>? legalities,
    Value<DateTime?>? releasedAt,
    Value<String?>? rawJson,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CachedCardsCompanion(
      scryfallId: scryfallId ?? this.scryfallId,
      oracleId: oracleId ?? this.oracleId,
      oracleName: oracleName ?? this.oracleName,
      printedName: printedName ?? this.printedName,
      setCode: setCode ?? this.setCode,
      setName: setName ?? this.setName,
      collectorNumber: collectorNumber ?? this.collectorNumber,
      lang: lang ?? this.lang,
      rarity: rarity ?? this.rarity,
      colors: colors ?? this.colors,
      colorIdentity: colorIdentity ?? this.colorIdentity,
      typeLine: typeLine ?? this.typeLine,
      manaCost: manaCost ?? this.manaCost,
      cmc: cmc ?? this.cmc,
      cardmarketId: cardmarketId ?? this.cardmarketId,
      gameChanger: gameChanger ?? this.gameChanger,
      imageSmall: imageSmall ?? this.imageSmall,
      imageNormal: imageNormal ?? this.imageNormal,
      imageArtCrop: imageArtCrop ?? this.imageArtCrop,
      priceEur: priceEur ?? this.priceEur,
      priceEurFoil: priceEurFoil ?? this.priceEurFoil,
      hasNonFoil: hasNonFoil ?? this.hasNonFoil,
      hasFoil: hasFoil ?? this.hasFoil,
      legalities: legalities ?? this.legalities,
      releasedAt: releasedAt ?? this.releasedAt,
      rawJson: rawJson ?? this.rawJson,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scryfallId.present) {
      map['scryfall_id'] = Variable<String>(scryfallId.value);
    }
    if (oracleId.present) {
      map['oracle_id'] = Variable<String>(oracleId.value);
    }
    if (oracleName.present) {
      map['oracle_name'] = Variable<String>(oracleName.value);
    }
    if (printedName.present) {
      map['printed_name'] = Variable<String>(printedName.value);
    }
    if (setCode.present) {
      map['set_code'] = Variable<String>(setCode.value);
    }
    if (setName.present) {
      map['set_name'] = Variable<String>(setName.value);
    }
    if (collectorNumber.present) {
      map['collector_number'] = Variable<String>(collectorNumber.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(
        $CachedCardsTable.$converterlang.toSql(lang.value),
      );
    }
    if (rarity.present) {
      map['rarity'] = Variable<String>(
        $CachedCardsTable.$converterrarity.toSql(rarity.value),
      );
    }
    if (colors.present) {
      map['colors'] = Variable<String>(
        $CachedCardsTable.$convertercolors.toSql(colors.value),
      );
    }
    if (colorIdentity.present) {
      map['color_identity'] = Variable<String>(
        $CachedCardsTable.$convertercolorIdentity.toSql(colorIdentity.value),
      );
    }
    if (typeLine.present) {
      map['type_line'] = Variable<String>(typeLine.value);
    }
    if (manaCost.present) {
      map['mana_cost'] = Variable<String>(manaCost.value);
    }
    if (cmc.present) {
      map['cmc'] = Variable<double>(cmc.value);
    }
    if (cardmarketId.present) {
      map['cardmarket_id'] = Variable<int>(cardmarketId.value);
    }
    if (gameChanger.present) {
      map['game_changer'] = Variable<bool>(gameChanger.value);
    }
    if (imageSmall.present) {
      map['image_small'] = Variable<String>(imageSmall.value);
    }
    if (imageNormal.present) {
      map['image_normal'] = Variable<String>(imageNormal.value);
    }
    if (imageArtCrop.present) {
      map['image_art_crop'] = Variable<String>(imageArtCrop.value);
    }
    if (priceEur.present) {
      map['price_eur'] = Variable<int>(
        $CachedCardsTable.$converterpriceEurn.toSql(priceEur.value),
      );
    }
    if (priceEurFoil.present) {
      map['price_eur_foil'] = Variable<int>(
        $CachedCardsTable.$converterpriceEurFoiln.toSql(priceEurFoil.value),
      );
    }
    if (hasNonFoil.present) {
      map['has_non_foil'] = Variable<bool>(hasNonFoil.value);
    }
    if (hasFoil.present) {
      map['has_foil'] = Variable<bool>(hasFoil.value);
    }
    if (legalities.present) {
      map['legalities'] = Variable<String>(
        $CachedCardsTable.$converterlegalities.toSql(legalities.value),
      );
    }
    if (releasedAt.present) {
      map['released_at'] = Variable<DateTime>(releasedAt.value);
    }
    if (rawJson.present) {
      map['raw_json'] = Variable<String>(rawJson.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedCardsCompanion(')
          ..write('scryfallId: $scryfallId, ')
          ..write('oracleId: $oracleId, ')
          ..write('oracleName: $oracleName, ')
          ..write('printedName: $printedName, ')
          ..write('setCode: $setCode, ')
          ..write('setName: $setName, ')
          ..write('collectorNumber: $collectorNumber, ')
          ..write('lang: $lang, ')
          ..write('rarity: $rarity, ')
          ..write('colors: $colors, ')
          ..write('colorIdentity: $colorIdentity, ')
          ..write('typeLine: $typeLine, ')
          ..write('manaCost: $manaCost, ')
          ..write('cmc: $cmc, ')
          ..write('cardmarketId: $cardmarketId, ')
          ..write('gameChanger: $gameChanger, ')
          ..write('imageSmall: $imageSmall, ')
          ..write('imageNormal: $imageNormal, ')
          ..write('imageArtCrop: $imageArtCrop, ')
          ..write('priceEur: $priceEur, ')
          ..write('priceEurFoil: $priceEurFoil, ')
          ..write('hasNonFoil: $hasNonFoil, ')
          ..write('hasFoil: $hasFoil, ')
          ..write('legalities: $legalities, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('rawJson: $rawJson, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardNamesTable extends CardNames
    with TableInfo<$CardNamesTable, CardNameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardNamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedMeta = const VerificationMeta(
    'normalized',
  );
  @override
  late final GeneratedColumn<String> normalized = GeneratedColumn<String>(
    'normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardLanguage, String> lang =
      GeneratedColumn<String>(
        'lang',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('en'),
      ).withConverter<CardLanguage>($CardNamesTable.$converterlang);
  static const VerificationMeta _oracleNameMeta = const VerificationMeta(
    'oracleName',
  );
  @override
  late final GeneratedColumn<String> oracleName = GeneratedColumn<String>(
    'oracle_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [name, normalized, lang, oracleName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_names';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardNameRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized')) {
      context.handle(
        _normalizedMeta,
        normalized.isAcceptableOrUnknown(data['normalized']!, _normalizedMeta),
      );
    } else if (isInserting) {
      context.missing(_normalizedMeta);
    }
    if (data.containsKey('oracle_name')) {
      context.handle(
        _oracleNameMeta,
        oracleName.isAcceptableOrUnknown(data['oracle_name']!, _oracleNameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name, lang};
  @override
  CardNameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardNameRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized'],
      )!,
      lang: $CardNamesTable.$converterlang.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}lang'],
        )!,
      ),
      oracleName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oracle_name'],
      ),
    );
  }

  @override
  $CardNamesTable createAlias(String alias) {
    return $CardNamesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardLanguage, String, String> $converterlang =
      const EnumNameConverter<CardLanguage>(CardLanguage.values);
}

class CardNameRow extends DataClass implements Insertable<CardNameRow> {
  /// Nome come appare sulla carta (oracle inglese o `printed_name`).
  final String name;

  /// Nome normalizzato (minuscolo, senza accenti/punteggiatura,
  /// `normalizeCardName`).
  final String normalized;

  /// Lingua del nome: `en` per i nomi oracle (default), la lingua della
  /// stampa per i nomi stampati non inglesi.
  final CardLanguage lang;

  /// Per i nomi stampati: il nome oracle corrispondente; `null` se [name] è
  /// già il nome oracle.
  final String? oracleName;
  const CardNameRow({
    required this.name,
    required this.normalized,
    required this.lang,
    this.oracleName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['normalized'] = Variable<String>(normalized);
    {
      map['lang'] = Variable<String>(
        $CardNamesTable.$converterlang.toSql(lang),
      );
    }
    if (!nullToAbsent || oracleName != null) {
      map['oracle_name'] = Variable<String>(oracleName);
    }
    return map;
  }

  CardNamesCompanion toCompanion(bool nullToAbsent) {
    return CardNamesCompanion(
      name: Value(name),
      normalized: Value(normalized),
      lang: Value(lang),
      oracleName: oracleName == null && nullToAbsent
          ? const Value.absent()
          : Value(oracleName),
    );
  }

  factory CardNameRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardNameRow(
      name: serializer.fromJson<String>(json['name']),
      normalized: serializer.fromJson<String>(json['normalized']),
      lang: $CardNamesTable.$converterlang.fromJson(
        serializer.fromJson<String>(json['lang']),
      ),
      oracleName: serializer.fromJson<String?>(json['oracleName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'normalized': serializer.toJson<String>(normalized),
      'lang': serializer.toJson<String>(
        $CardNamesTable.$converterlang.toJson(lang),
      ),
      'oracleName': serializer.toJson<String?>(oracleName),
    };
  }

  CardNameRow copyWith({
    String? name,
    String? normalized,
    CardLanguage? lang,
    Value<String?> oracleName = const Value.absent(),
  }) => CardNameRow(
    name: name ?? this.name,
    normalized: normalized ?? this.normalized,
    lang: lang ?? this.lang,
    oracleName: oracleName.present ? oracleName.value : this.oracleName,
  );
  CardNameRow copyWithCompanion(CardNamesCompanion data) {
    return CardNameRow(
      name: data.name.present ? data.name.value : this.name,
      normalized: data.normalized.present
          ? data.normalized.value
          : this.normalized,
      lang: data.lang.present ? data.lang.value : this.lang,
      oracleName: data.oracleName.present
          ? data.oracleName.value
          : this.oracleName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardNameRow(')
          ..write('name: $name, ')
          ..write('normalized: $normalized, ')
          ..write('lang: $lang, ')
          ..write('oracleName: $oracleName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, normalized, lang, oracleName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardNameRow &&
          other.name == this.name &&
          other.normalized == this.normalized &&
          other.lang == this.lang &&
          other.oracleName == this.oracleName);
}

class CardNamesCompanion extends UpdateCompanion<CardNameRow> {
  final Value<String> name;
  final Value<String> normalized;
  final Value<CardLanguage> lang;
  final Value<String?> oracleName;
  final Value<int> rowid;
  const CardNamesCompanion({
    this.name = const Value.absent(),
    this.normalized = const Value.absent(),
    this.lang = const Value.absent(),
    this.oracleName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardNamesCompanion.insert({
    required String name,
    required String normalized,
    this.lang = const Value.absent(),
    this.oracleName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       normalized = Value(normalized);
  static Insertable<CardNameRow> custom({
    Expression<String>? name,
    Expression<String>? normalized,
    Expression<String>? lang,
    Expression<String>? oracleName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (normalized != null) 'normalized': normalized,
      if (lang != null) 'lang': lang,
      if (oracleName != null) 'oracle_name': oracleName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardNamesCompanion copyWith({
    Value<String>? name,
    Value<String>? normalized,
    Value<CardLanguage>? lang,
    Value<String?>? oracleName,
    Value<int>? rowid,
  }) {
    return CardNamesCompanion(
      name: name ?? this.name,
      normalized: normalized ?? this.normalized,
      lang: lang ?? this.lang,
      oracleName: oracleName ?? this.oracleName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalized.present) {
      map['normalized'] = Variable<String>(normalized.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(
        $CardNamesTable.$converterlang.toSql(lang.value),
      );
    }
    if (oracleName.present) {
      map['oracle_name'] = Variable<String>(oracleName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardNamesCompanion(')
          ..write('name: $name, ')
          ..write('normalized: $normalized, ')
          ..write('lang: $lang, ')
          ..write('oracleName: $oracleName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardSetsTable extends CardSets
    with TableInfo<$CardSetsTable, CardSetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _releasedAtMeta = const VerificationMeta(
    'releasedAt',
  );
  @override
  late final GeneratedColumn<DateTime> releasedAt = GeneratedColumn<DateTime>(
    'released_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconSvgUriMeta = const VerificationMeta(
    'iconSvgUri',
  );
  @override
  late final GeneratedColumn<String> iconSvgUri = GeneratedColumn<String>(
    'icon_svg_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cardCountMeta = const VerificationMeta(
    'cardCount',
  );
  @override
  late final GeneratedColumn<int> cardCount = GeneratedColumn<int>(
    'card_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    name,
    releasedAt,
    iconSvgUri,
    cardCount,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardSetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('released_at')) {
      context.handle(
        _releasedAtMeta,
        releasedAt.isAcceptableOrUnknown(data['released_at']!, _releasedAtMeta),
      );
    }
    if (data.containsKey('icon_svg_uri')) {
      context.handle(
        _iconSvgUriMeta,
        iconSvgUri.isAcceptableOrUnknown(
          data['icon_svg_uri']!,
          _iconSvgUriMeta,
        ),
      );
    }
    if (data.containsKey('card_count')) {
      context.handle(
        _cardCountMeta,
        cardCount.isAcceptableOrUnknown(data['card_count']!, _cardCountMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  CardSetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardSetRow(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      releasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}released_at'],
      ),
      iconSvgUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_svg_uri'],
      ),
      cardCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_count'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CardSetsTable createAlias(String alias) {
    return $CardSetsTable(attachedDatabase, alias);
  }
}

class CardSetRow extends DataClass implements Insertable<CardSetRow> {
  final String code;
  final String name;
  final DateTime? releasedAt;
  final String? iconSvgUri;
  final int cardCount;
  final DateTime fetchedAt;
  const CardSetRow({
    required this.code,
    required this.name,
    this.releasedAt,
    this.iconSvgUri,
    required this.cardCount,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || releasedAt != null) {
      map['released_at'] = Variable<DateTime>(releasedAt);
    }
    if (!nullToAbsent || iconSvgUri != null) {
      map['icon_svg_uri'] = Variable<String>(iconSvgUri);
    }
    map['card_count'] = Variable<int>(cardCount);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CardSetsCompanion toCompanion(bool nullToAbsent) {
    return CardSetsCompanion(
      code: Value(code),
      name: Value(name),
      releasedAt: releasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(releasedAt),
      iconSvgUri: iconSvgUri == null && nullToAbsent
          ? const Value.absent()
          : Value(iconSvgUri),
      cardCount: Value(cardCount),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CardSetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardSetRow(
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      releasedAt: serializer.fromJson<DateTime?>(json['releasedAt']),
      iconSvgUri: serializer.fromJson<String?>(json['iconSvgUri']),
      cardCount: serializer.fromJson<int>(json['cardCount']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'releasedAt': serializer.toJson<DateTime?>(releasedAt),
      'iconSvgUri': serializer.toJson<String?>(iconSvgUri),
      'cardCount': serializer.toJson<int>(cardCount),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CardSetRow copyWith({
    String? code,
    String? name,
    Value<DateTime?> releasedAt = const Value.absent(),
    Value<String?> iconSvgUri = const Value.absent(),
    int? cardCount,
    DateTime? fetchedAt,
  }) => CardSetRow(
    code: code ?? this.code,
    name: name ?? this.name,
    releasedAt: releasedAt.present ? releasedAt.value : this.releasedAt,
    iconSvgUri: iconSvgUri.present ? iconSvgUri.value : this.iconSvgUri,
    cardCount: cardCount ?? this.cardCount,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CardSetRow copyWithCompanion(CardSetsCompanion data) {
    return CardSetRow(
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      releasedAt: data.releasedAt.present
          ? data.releasedAt.value
          : this.releasedAt,
      iconSvgUri: data.iconSvgUri.present
          ? data.iconSvgUri.value
          : this.iconSvgUri,
      cardCount: data.cardCount.present ? data.cardCount.value : this.cardCount,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardSetRow(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('iconSvgUri: $iconSvgUri, ')
          ..write('cardCount: $cardCount, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(code, name, releasedAt, iconSvgUri, cardCount, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardSetRow &&
          other.code == this.code &&
          other.name == this.name &&
          other.releasedAt == this.releasedAt &&
          other.iconSvgUri == this.iconSvgUri &&
          other.cardCount == this.cardCount &&
          other.fetchedAt == this.fetchedAt);
}

class CardSetsCompanion extends UpdateCompanion<CardSetRow> {
  final Value<String> code;
  final Value<String> name;
  final Value<DateTime?> releasedAt;
  final Value<String?> iconSvgUri;
  final Value<int> cardCount;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CardSetsCompanion({
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.iconSvgUri = const Value.absent(),
    this.cardCount = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardSetsCompanion.insert({
    required String code,
    required String name,
    this.releasedAt = const Value.absent(),
    this.iconSvgUri = const Value.absent(),
    this.cardCount = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       name = Value(name),
       fetchedAt = Value(fetchedAt);
  static Insertable<CardSetRow> custom({
    Expression<String>? code,
    Expression<String>? name,
    Expression<DateTime>? releasedAt,
    Expression<String>? iconSvgUri,
    Expression<int>? cardCount,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (releasedAt != null) 'released_at': releasedAt,
      if (iconSvgUri != null) 'icon_svg_uri': iconSvgUri,
      if (cardCount != null) 'card_count': cardCount,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardSetsCompanion copyWith({
    Value<String>? code,
    Value<String>? name,
    Value<DateTime?>? releasedAt,
    Value<String?>? iconSvgUri,
    Value<int>? cardCount,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CardSetsCompanion(
      code: code ?? this.code,
      name: name ?? this.name,
      releasedAt: releasedAt ?? this.releasedAt,
      iconSvgUri: iconSvgUri ?? this.iconSvgUri,
      cardCount: cardCount ?? this.cardCount,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (releasedAt.present) {
      map['released_at'] = Variable<DateTime>(releasedAt.value);
    }
    if (iconSvgUri.present) {
      map['icon_svg_uri'] = Variable<String>(iconSvgUri.value);
    }
    if (cardCount.present) {
      map['card_count'] = Variable<int>(cardCount.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardSetsCompanion(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('iconSvgUri: $iconSvgUri, ')
          ..write('cardCount: $cardCount, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StorageLocationsTable extends StorageLocations
    with TableInfo<$StorageLocationsTable, StorageLocationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StorageLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StorageLocationKind, String>
  kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<StorageLocationKind>($StorageLocationsTable.$converterkind);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, kind, sortOrder, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'storage_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<StorageLocationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StorageLocationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StorageLocationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $StorageLocationsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StorageLocationsTable createAlias(String alias) {
    return $StorageLocationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StorageLocationKind, String, String>
  $converterkind = const EnumNameConverter<StorageLocationKind>(
    StorageLocationKind.values,
  );
}

class StorageLocationRow extends DataClass
    implements Insertable<StorageLocationRow> {
  final int id;
  final String name;
  final StorageLocationKind kind;
  final int sortOrder;
  final DateTime createdAt;
  const StorageLocationRow({
    required this.id,
    required this.name,
    required this.kind,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>(
        $StorageLocationsTable.$converterkind.toSql(kind),
      );
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StorageLocationsCompanion toCompanion(bool nullToAbsent) {
    return StorageLocationsCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory StorageLocationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StorageLocationRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: $StorageLocationsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $StorageLocationsTable.$converterkind.toJson(kind),
      ),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StorageLocationRow copyWith({
    int? id,
    String? name,
    StorageLocationKind? kind,
    int? sortOrder,
    DateTime? createdAt,
  }) => StorageLocationRow(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  StorageLocationRow copyWithCompanion(StorageLocationsCompanion data) {
    return StorageLocationRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StorageLocationRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, kind, sortOrder, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StorageLocationRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class StorageLocationsCompanion extends UpdateCompanion<StorageLocationRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<StorageLocationKind> kind;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  const StorageLocationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StorageLocationsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required StorageLocationKind kind,
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<StorageLocationRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StorageLocationsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<StorageLocationKind>? kind,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
  }) {
    return StorageLocationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $StorageLocationsTable.$converterkind.toSql(kind.value),
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StorageLocationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DecksTable extends Decks with TableInfo<$DecksTable, DeckRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeckFormat, String> format =
      GeneratedColumn<String>(
        'format',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeckFormat>($DecksTable.$converterformat);
  @override
  late final GeneratedColumnWithTypeConverter<List<MtgColor>, String> colors =
      GeneratedColumn<String>(
        'colors',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      ).withConverter<List<MtgColor>>($DecksTable.$convertercolors);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  commanderNames = GeneratedColumn<String>(
    'commander_names',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($DecksTable.$convertercommanderNames);
  @override
  late final GeneratedColumnWithTypeConverter<DeckSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeckSource>($DecksTable.$convertersource);
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bracketMeta = const VerificationMeta(
    'bracket',
  );
  @override
  late final GeneratedColumn<int> bracket = GeneratedColumn<int>(
    'bracket',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _protectCardsMeta = const VerificationMeta(
    'protectCards',
  );
  @override
  late final GeneratedColumn<bool> protectCards = GeneratedColumn<bool>(
    'protect_cards',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("protect_cards" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    format,
    colors,
    commanderNames,
    source,
    sourceUrl,
    bracket,
    protectCards,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('bracket')) {
      context.handle(
        _bracketMeta,
        bracket.isAcceptableOrUnknown(data['bracket']!, _bracketMeta),
      );
    }
    if (data.containsKey('protect_cards')) {
      context.handle(
        _protectCardsMeta,
        protectCards.isAcceptableOrUnknown(
          data['protect_cards']!,
          _protectCardsMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeckRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      format: $DecksTable.$converterformat.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}format'],
        )!,
      ),
      colors: $DecksTable.$convertercolors.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}colors'],
        )!,
      ),
      commanderNames: $DecksTable.$convertercommanderNames.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}commander_names'],
        )!,
      ),
      source: $DecksTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      bracket: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bracket'],
      ),
      protectCards: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}protect_cards'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DecksTable createAlias(String alias) {
    return $DecksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DeckFormat, String, String> $converterformat =
      const EnumNameConverter<DeckFormat>(DeckFormat.values);
  static TypeConverter<List<MtgColor>, String> $convertercolors =
      const MtgColorsConverter();
  static TypeConverter<List<String>, String> $convertercommanderNames =
      const StringListConverter();
  static JsonTypeConverter2<DeckSource, String, String> $convertersource =
      const EnumNameConverter<DeckSource>(DeckSource.values);
}

class DeckRow extends DataClass implements Insertable<DeckRow> {
  final int id;
  final String name;
  final DeckFormat format;
  final List<MtgColor> colors;
  final List<String> commanderNames;
  final DeckSource source;
  final String? sourceUrl;
  final int? bracket;
  final bool protectCards;
  final DateTime createdAt;
  final DateTime updatedAt;
  const DeckRow({
    required this.id,
    required this.name,
    required this.format,
    required this.colors,
    required this.commanderNames,
    required this.source,
    this.sourceUrl,
    this.bracket,
    required this.protectCards,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['format'] = Variable<String>(
        $DecksTable.$converterformat.toSql(format),
      );
    }
    {
      map['colors'] = Variable<String>(
        $DecksTable.$convertercolors.toSql(colors),
      );
    }
    {
      map['commander_names'] = Variable<String>(
        $DecksTable.$convertercommanderNames.toSql(commanderNames),
      );
    }
    {
      map['source'] = Variable<String>(
        $DecksTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || bracket != null) {
      map['bracket'] = Variable<int>(bracket);
    }
    map['protect_cards'] = Variable<bool>(protectCards);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DecksCompanion toCompanion(bool nullToAbsent) {
    return DecksCompanion(
      id: Value(id),
      name: Value(name),
      format: Value(format),
      colors: Value(colors),
      commanderNames: Value(commanderNames),
      source: Value(source),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      bracket: bracket == null && nullToAbsent
          ? const Value.absent()
          : Value(bracket),
      protectCards: Value(protectCards),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DeckRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      format: $DecksTable.$converterformat.fromJson(
        serializer.fromJson<String>(json['format']),
      ),
      colors: serializer.fromJson<List<MtgColor>>(json['colors']),
      commanderNames: serializer.fromJson<List<String>>(json['commanderNames']),
      source: $DecksTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      bracket: serializer.fromJson<int?>(json['bracket']),
      protectCards: serializer.fromJson<bool>(json['protectCards']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'format': serializer.toJson<String>(
        $DecksTable.$converterformat.toJson(format),
      ),
      'colors': serializer.toJson<List<MtgColor>>(colors),
      'commanderNames': serializer.toJson<List<String>>(commanderNames),
      'source': serializer.toJson<String>(
        $DecksTable.$convertersource.toJson(source),
      ),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'bracket': serializer.toJson<int?>(bracket),
      'protectCards': serializer.toJson<bool>(protectCards),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DeckRow copyWith({
    int? id,
    String? name,
    DeckFormat? format,
    List<MtgColor>? colors,
    List<String>? commanderNames,
    DeckSource? source,
    Value<String?> sourceUrl = const Value.absent(),
    Value<int?> bracket = const Value.absent(),
    bool? protectCards,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => DeckRow(
    id: id ?? this.id,
    name: name ?? this.name,
    format: format ?? this.format,
    colors: colors ?? this.colors,
    commanderNames: commanderNames ?? this.commanderNames,
    source: source ?? this.source,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    bracket: bracket.present ? bracket.value : this.bracket,
    protectCards: protectCards ?? this.protectCards,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DeckRow copyWithCompanion(DecksCompanion data) {
    return DeckRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      format: data.format.present ? data.format.value : this.format,
      colors: data.colors.present ? data.colors.value : this.colors,
      commanderNames: data.commanderNames.present
          ? data.commanderNames.value
          : this.commanderNames,
      source: data.source.present ? data.source.value : this.source,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      bracket: data.bracket.present ? data.bracket.value : this.bracket,
      protectCards: data.protectCards.present
          ? data.protectCards.value
          : this.protectCards,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('format: $format, ')
          ..write('colors: $colors, ')
          ..write('commanderNames: $commanderNames, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('bracket: $bracket, ')
          ..write('protectCards: $protectCards, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    format,
    colors,
    commanderNames,
    source,
    sourceUrl,
    bracket,
    protectCards,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.format == this.format &&
          other.colors == this.colors &&
          other.commanderNames == this.commanderNames &&
          other.source == this.source &&
          other.sourceUrl == this.sourceUrl &&
          other.bracket == this.bracket &&
          other.protectCards == this.protectCards &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DecksCompanion extends UpdateCompanion<DeckRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<DeckFormat> format;
  final Value<List<MtgColor>> colors;
  final Value<List<String>> commanderNames;
  final Value<DeckSource> source;
  final Value<String?> sourceUrl;
  final Value<int?> bracket;
  final Value<bool> protectCards;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const DecksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.format = const Value.absent(),
    this.colors = const Value.absent(),
    this.commanderNames = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.bracket = const Value.absent(),
    this.protectCards = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DecksCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DeckFormat format,
    this.colors = const Value.absent(),
    this.commanderNames = const Value.absent(),
    required DeckSource source,
    this.sourceUrl = const Value.absent(),
    this.bracket = const Value.absent(),
    this.protectCards = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       format = Value(format),
       source = Value(source),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DeckRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? format,
    Expression<String>? colors,
    Expression<String>? commanderNames,
    Expression<String>? source,
    Expression<String>? sourceUrl,
    Expression<int>? bracket,
    Expression<bool>? protectCards,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (format != null) 'format': format,
      if (colors != null) 'colors': colors,
      if (commanderNames != null) 'commander_names': commanderNames,
      if (source != null) 'source': source,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (bracket != null) 'bracket': bracket,
      if (protectCards != null) 'protect_cards': protectCards,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DecksCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DeckFormat>? format,
    Value<List<MtgColor>>? colors,
    Value<List<String>>? commanderNames,
    Value<DeckSource>? source,
    Value<String?>? sourceUrl,
    Value<int?>? bracket,
    Value<bool>? protectCards,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return DecksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      format: format ?? this.format,
      colors: colors ?? this.colors,
      commanderNames: commanderNames ?? this.commanderNames,
      source: source ?? this.source,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      bracket: bracket ?? this.bracket,
      protectCards: protectCards ?? this.protectCards,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(
        $DecksTable.$converterformat.toSql(format.value),
      );
    }
    if (colors.present) {
      map['colors'] = Variable<String>(
        $DecksTable.$convertercolors.toSql(colors.value),
      );
    }
    if (commanderNames.present) {
      map['commander_names'] = Variable<String>(
        $DecksTable.$convertercommanderNames.toSql(commanderNames.value),
      );
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $DecksTable.$convertersource.toSql(source.value),
      );
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (bracket.present) {
      map['bracket'] = Variable<int>(bracket.value);
    }
    if (protectCards.present) {
      map['protect_cards'] = Variable<bool>(protectCards.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('format: $format, ')
          ..write('colors: $colors, ')
          ..write('commanderNames: $commanderNames, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('bracket: $bracket, ')
          ..write('protectCards: $protectCards, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $InventoryItemsTable extends InventoryItems
    with TableInfo<$InventoryItemsTable, InventoryItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _scryfallIdMeta = const VerificationMeta(
    'scryfallId',
  );
  @override
  late final GeneratedColumn<String> scryfallId = GeneratedColumn<String>(
    'scryfall_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardNameMeta = const VerificationMeta(
    'cardName',
  );
  @override
  late final GeneratedColumn<String> cardName = GeneratedColumn<String>(
    'card_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _printJsonMeta = const VerificationMeta(
    'printJson',
  );
  @override
  late final GeneratedColumn<String> printJson = GeneratedColumn<String>(
    'print_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardLanguage, String> language =
      GeneratedColumn<String>(
        'language',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardLanguage>($InventoryItemsTable.$converterlanguage);
  static const VerificationMeta _foilMeta = const VerificationMeta('foil');
  @override
  late final GeneratedColumn<bool> foil = GeneratedColumn<bool>(
    'foil',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("foil" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Condition, String> condition =
      GeneratedColumn<String>(
        'condition',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Condition>($InventoryItemsTable.$convertercondition);
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<int> locationId = GeneratedColumn<int>(
    'location_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES storage_locations (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ItemStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ItemStatus>($InventoryItemsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> askingPrice =
      GeneratedColumn<int>(
        'asking_price',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($InventoryItemsTable.$converteraskingPricen);
  @override
  late final GeneratedColumnWithTypeConverter<Set<Marketplace>, String> sellOn =
      GeneratedColumn<String>(
        'sell_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('cardmarket,cardtrader'),
      ).withConverter<Set<Marketplace>>($InventoryItemsTable.$convertersellOn);
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<int> deckId = GeneratedColumn<int>(
    'deck_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scryfallId,
    cardName,
    printJson,
    language,
    foil,
    condition,
    locationId,
    page,
    quantity,
    status,
    askingPrice,
    sellOn,
    deckId,
    notes,
    addedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('scryfall_id')) {
      context.handle(
        _scryfallIdMeta,
        scryfallId.isAcceptableOrUnknown(data['scryfall_id']!, _scryfallIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scryfallIdMeta);
    }
    if (data.containsKey('card_name')) {
      context.handle(
        _cardNameMeta,
        cardName.isAcceptableOrUnknown(data['card_name']!, _cardNameMeta),
      );
    } else if (isInserting) {
      context.missing(_cardNameMeta);
    }
    if (data.containsKey('print_json')) {
      context.handle(
        _printJsonMeta,
        printJson.isAcceptableOrUnknown(data['print_json']!, _printJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_printJsonMeta);
    }
    if (data.containsKey('foil')) {
      context.handle(
        _foilMeta,
        foil.isAcceptableOrUnknown(data['foil']!, _foilMeta),
      );
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InventoryItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      scryfallId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scryfall_id'],
      )!,
      cardName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_name'],
      )!,
      printJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}print_json'],
      )!,
      language: $InventoryItemsTable.$converterlanguage.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}language'],
        )!,
      ),
      foil: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}foil'],
      )!,
      condition: $InventoryItemsTable.$convertercondition.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}condition'],
        )!,
      ),
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_id'],
      ),
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      status: $InventoryItemsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      askingPrice: $InventoryItemsTable.$converteraskingPricen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}asking_price'],
        ),
      ),
      sellOn: $InventoryItemsTable.$convertersellOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sell_on'],
        )!,
      ),
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deck_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $InventoryItemsTable createAlias(String alias) {
    return $InventoryItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardLanguage, String, String> $converterlanguage =
      const EnumNameConverter<CardLanguage>(CardLanguage.values);
  static JsonTypeConverter2<Condition, String, String> $convertercondition =
      const EnumNameConverter<Condition>(Condition.values);
  static JsonTypeConverter2<ItemStatus, String, String> $converterstatus =
      const EnumNameConverter<ItemStatus>(ItemStatus.values);
  static TypeConverter<Money, int> $converteraskingPrice =
      const MoneyConverter();
  static TypeConverter<Money?, int?> $converteraskingPricen =
      NullAwareTypeConverter.wrap($converteraskingPrice);
  static TypeConverter<Set<Marketplace>, String> $convertersellOn =
      const MarketplaceSetConverter();
}

class InventoryItemRow extends DataClass
    implements Insertable<InventoryItemRow> {
  final int id;

  /// Id Scryfall della stampa. Nessuna FK verso [CachedCards]: la cache può
  /// essere invalidata, l'inventario no. Lo snapshot è in [printJson].
  final String scryfallId;

  /// Nome oracle denormalizzato (ricerca e matching mazzi): salvare
  /// `CardPrint.oracleName`; il matching usa `cardNameKey` in Dart.
  final String cardName;

  /// `CardPrint.toJson()` al momento dell'inserimento/ultimo refresh.
  final String printJson;
  final CardLanguage language;
  final bool foil;
  final Condition condition;
  final int? locationId;
  final int? page;
  final int quantity;
  final ItemStatus status;
  final Money? askingPrice;
  final Set<Marketplace> sellOn;
  final int? deckId;
  final String? notes;
  final DateTime addedAt;
  final DateTime updatedAt;
  const InventoryItemRow({
    required this.id,
    required this.scryfallId,
    required this.cardName,
    required this.printJson,
    required this.language,
    required this.foil,
    required this.condition,
    this.locationId,
    this.page,
    required this.quantity,
    required this.status,
    this.askingPrice,
    required this.sellOn,
    this.deckId,
    this.notes,
    required this.addedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['scryfall_id'] = Variable<String>(scryfallId);
    map['card_name'] = Variable<String>(cardName);
    map['print_json'] = Variable<String>(printJson);
    {
      map['language'] = Variable<String>(
        $InventoryItemsTable.$converterlanguage.toSql(language),
      );
    }
    map['foil'] = Variable<bool>(foil);
    {
      map['condition'] = Variable<String>(
        $InventoryItemsTable.$convertercondition.toSql(condition),
      );
    }
    if (!nullToAbsent || locationId != null) {
      map['location_id'] = Variable<int>(locationId);
    }
    if (!nullToAbsent || page != null) {
      map['page'] = Variable<int>(page);
    }
    map['quantity'] = Variable<int>(quantity);
    {
      map['status'] = Variable<String>(
        $InventoryItemsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || askingPrice != null) {
      map['asking_price'] = Variable<int>(
        $InventoryItemsTable.$converteraskingPricen.toSql(askingPrice),
      );
    }
    {
      map['sell_on'] = Variable<String>(
        $InventoryItemsTable.$convertersellOn.toSql(sellOn),
      );
    }
    if (!nullToAbsent || deckId != null) {
      map['deck_id'] = Variable<int>(deckId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  InventoryItemsCompanion toCompanion(bool nullToAbsent) {
    return InventoryItemsCompanion(
      id: Value(id),
      scryfallId: Value(scryfallId),
      cardName: Value(cardName),
      printJson: Value(printJson),
      language: Value(language),
      foil: Value(foil),
      condition: Value(condition),
      locationId: locationId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationId),
      page: page == null && nullToAbsent ? const Value.absent() : Value(page),
      quantity: Value(quantity),
      status: Value(status),
      askingPrice: askingPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(askingPrice),
      sellOn: Value(sellOn),
      deckId: deckId == null && nullToAbsent
          ? const Value.absent()
          : Value(deckId),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      addedAt: Value(addedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InventoryItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryItemRow(
      id: serializer.fromJson<int>(json['id']),
      scryfallId: serializer.fromJson<String>(json['scryfallId']),
      cardName: serializer.fromJson<String>(json['cardName']),
      printJson: serializer.fromJson<String>(json['printJson']),
      language: $InventoryItemsTable.$converterlanguage.fromJson(
        serializer.fromJson<String>(json['language']),
      ),
      foil: serializer.fromJson<bool>(json['foil']),
      condition: $InventoryItemsTable.$convertercondition.fromJson(
        serializer.fromJson<String>(json['condition']),
      ),
      locationId: serializer.fromJson<int?>(json['locationId']),
      page: serializer.fromJson<int?>(json['page']),
      quantity: serializer.fromJson<int>(json['quantity']),
      status: $InventoryItemsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      askingPrice: serializer.fromJson<Money?>(json['askingPrice']),
      sellOn: serializer.fromJson<Set<Marketplace>>(json['sellOn']),
      deckId: serializer.fromJson<int?>(json['deckId']),
      notes: serializer.fromJson<String?>(json['notes']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'scryfallId': serializer.toJson<String>(scryfallId),
      'cardName': serializer.toJson<String>(cardName),
      'printJson': serializer.toJson<String>(printJson),
      'language': serializer.toJson<String>(
        $InventoryItemsTable.$converterlanguage.toJson(language),
      ),
      'foil': serializer.toJson<bool>(foil),
      'condition': serializer.toJson<String>(
        $InventoryItemsTable.$convertercondition.toJson(condition),
      ),
      'locationId': serializer.toJson<int?>(locationId),
      'page': serializer.toJson<int?>(page),
      'quantity': serializer.toJson<int>(quantity),
      'status': serializer.toJson<String>(
        $InventoryItemsTable.$converterstatus.toJson(status),
      ),
      'askingPrice': serializer.toJson<Money?>(askingPrice),
      'sellOn': serializer.toJson<Set<Marketplace>>(sellOn),
      'deckId': serializer.toJson<int?>(deckId),
      'notes': serializer.toJson<String?>(notes),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  InventoryItemRow copyWith({
    int? id,
    String? scryfallId,
    String? cardName,
    String? printJson,
    CardLanguage? language,
    bool? foil,
    Condition? condition,
    Value<int?> locationId = const Value.absent(),
    Value<int?> page = const Value.absent(),
    int? quantity,
    ItemStatus? status,
    Value<Money?> askingPrice = const Value.absent(),
    Set<Marketplace>? sellOn,
    Value<int?> deckId = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? addedAt,
    DateTime? updatedAt,
  }) => InventoryItemRow(
    id: id ?? this.id,
    scryfallId: scryfallId ?? this.scryfallId,
    cardName: cardName ?? this.cardName,
    printJson: printJson ?? this.printJson,
    language: language ?? this.language,
    foil: foil ?? this.foil,
    condition: condition ?? this.condition,
    locationId: locationId.present ? locationId.value : this.locationId,
    page: page.present ? page.value : this.page,
    quantity: quantity ?? this.quantity,
    status: status ?? this.status,
    askingPrice: askingPrice.present ? askingPrice.value : this.askingPrice,
    sellOn: sellOn ?? this.sellOn,
    deckId: deckId.present ? deckId.value : this.deckId,
    notes: notes.present ? notes.value : this.notes,
    addedAt: addedAt ?? this.addedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  InventoryItemRow copyWithCompanion(InventoryItemsCompanion data) {
    return InventoryItemRow(
      id: data.id.present ? data.id.value : this.id,
      scryfallId: data.scryfallId.present
          ? data.scryfallId.value
          : this.scryfallId,
      cardName: data.cardName.present ? data.cardName.value : this.cardName,
      printJson: data.printJson.present ? data.printJson.value : this.printJson,
      language: data.language.present ? data.language.value : this.language,
      foil: data.foil.present ? data.foil.value : this.foil,
      condition: data.condition.present ? data.condition.value : this.condition,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      page: data.page.present ? data.page.value : this.page,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      status: data.status.present ? data.status.value : this.status,
      askingPrice: data.askingPrice.present
          ? data.askingPrice.value
          : this.askingPrice,
      sellOn: data.sellOn.present ? data.sellOn.value : this.sellOn,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      notes: data.notes.present ? data.notes.value : this.notes,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryItemRow(')
          ..write('id: $id, ')
          ..write('scryfallId: $scryfallId, ')
          ..write('cardName: $cardName, ')
          ..write('printJson: $printJson, ')
          ..write('language: $language, ')
          ..write('foil: $foil, ')
          ..write('condition: $condition, ')
          ..write('locationId: $locationId, ')
          ..write('page: $page, ')
          ..write('quantity: $quantity, ')
          ..write('status: $status, ')
          ..write('askingPrice: $askingPrice, ')
          ..write('sellOn: $sellOn, ')
          ..write('deckId: $deckId, ')
          ..write('notes: $notes, ')
          ..write('addedAt: $addedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scryfallId,
    cardName,
    printJson,
    language,
    foil,
    condition,
    locationId,
    page,
    quantity,
    status,
    askingPrice,
    sellOn,
    deckId,
    notes,
    addedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryItemRow &&
          other.id == this.id &&
          other.scryfallId == this.scryfallId &&
          other.cardName == this.cardName &&
          other.printJson == this.printJson &&
          other.language == this.language &&
          other.foil == this.foil &&
          other.condition == this.condition &&
          other.locationId == this.locationId &&
          other.page == this.page &&
          other.quantity == this.quantity &&
          other.status == this.status &&
          other.askingPrice == this.askingPrice &&
          other.sellOn == this.sellOn &&
          other.deckId == this.deckId &&
          other.notes == this.notes &&
          other.addedAt == this.addedAt &&
          other.updatedAt == this.updatedAt);
}

class InventoryItemsCompanion extends UpdateCompanion<InventoryItemRow> {
  final Value<int> id;
  final Value<String> scryfallId;
  final Value<String> cardName;
  final Value<String> printJson;
  final Value<CardLanguage> language;
  final Value<bool> foil;
  final Value<Condition> condition;
  final Value<int?> locationId;
  final Value<int?> page;
  final Value<int> quantity;
  final Value<ItemStatus> status;
  final Value<Money?> askingPrice;
  final Value<Set<Marketplace>> sellOn;
  final Value<int?> deckId;
  final Value<String?> notes;
  final Value<DateTime> addedAt;
  final Value<DateTime> updatedAt;
  const InventoryItemsCompanion({
    this.id = const Value.absent(),
    this.scryfallId = const Value.absent(),
    this.cardName = const Value.absent(),
    this.printJson = const Value.absent(),
    this.language = const Value.absent(),
    this.foil = const Value.absent(),
    this.condition = const Value.absent(),
    this.locationId = const Value.absent(),
    this.page = const Value.absent(),
    this.quantity = const Value.absent(),
    this.status = const Value.absent(),
    this.askingPrice = const Value.absent(),
    this.sellOn = const Value.absent(),
    this.deckId = const Value.absent(),
    this.notes = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  InventoryItemsCompanion.insert({
    this.id = const Value.absent(),
    required String scryfallId,
    required String cardName,
    required String printJson,
    required CardLanguage language,
    this.foil = const Value.absent(),
    required Condition condition,
    this.locationId = const Value.absent(),
    this.page = const Value.absent(),
    this.quantity = const Value.absent(),
    required ItemStatus status,
    this.askingPrice = const Value.absent(),
    this.sellOn = const Value.absent(),
    this.deckId = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime addedAt,
    required DateTime updatedAt,
  }) : scryfallId = Value(scryfallId),
       cardName = Value(cardName),
       printJson = Value(printJson),
       language = Value(language),
       condition = Value(condition),
       status = Value(status),
       addedAt = Value(addedAt),
       updatedAt = Value(updatedAt);
  static Insertable<InventoryItemRow> custom({
    Expression<int>? id,
    Expression<String>? scryfallId,
    Expression<String>? cardName,
    Expression<String>? printJson,
    Expression<String>? language,
    Expression<bool>? foil,
    Expression<String>? condition,
    Expression<int>? locationId,
    Expression<int>? page,
    Expression<int>? quantity,
    Expression<String>? status,
    Expression<int>? askingPrice,
    Expression<String>? sellOn,
    Expression<int>? deckId,
    Expression<String>? notes,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scryfallId != null) 'scryfall_id': scryfallId,
      if (cardName != null) 'card_name': cardName,
      if (printJson != null) 'print_json': printJson,
      if (language != null) 'language': language,
      if (foil != null) 'foil': foil,
      if (condition != null) 'condition': condition,
      if (locationId != null) 'location_id': locationId,
      if (page != null) 'page': page,
      if (quantity != null) 'quantity': quantity,
      if (status != null) 'status': status,
      if (askingPrice != null) 'asking_price': askingPrice,
      if (sellOn != null) 'sell_on': sellOn,
      if (deckId != null) 'deck_id': deckId,
      if (notes != null) 'notes': notes,
      if (addedAt != null) 'added_at': addedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  InventoryItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? scryfallId,
    Value<String>? cardName,
    Value<String>? printJson,
    Value<CardLanguage>? language,
    Value<bool>? foil,
    Value<Condition>? condition,
    Value<int?>? locationId,
    Value<int?>? page,
    Value<int>? quantity,
    Value<ItemStatus>? status,
    Value<Money?>? askingPrice,
    Value<Set<Marketplace>>? sellOn,
    Value<int?>? deckId,
    Value<String?>? notes,
    Value<DateTime>? addedAt,
    Value<DateTime>? updatedAt,
  }) {
    return InventoryItemsCompanion(
      id: id ?? this.id,
      scryfallId: scryfallId ?? this.scryfallId,
      cardName: cardName ?? this.cardName,
      printJson: printJson ?? this.printJson,
      language: language ?? this.language,
      foil: foil ?? this.foil,
      condition: condition ?? this.condition,
      locationId: locationId ?? this.locationId,
      page: page ?? this.page,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
      askingPrice: askingPrice ?? this.askingPrice,
      sellOn: sellOn ?? this.sellOn,
      deckId: deckId ?? this.deckId,
      notes: notes ?? this.notes,
      addedAt: addedAt ?? this.addedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (scryfallId.present) {
      map['scryfall_id'] = Variable<String>(scryfallId.value);
    }
    if (cardName.present) {
      map['card_name'] = Variable<String>(cardName.value);
    }
    if (printJson.present) {
      map['print_json'] = Variable<String>(printJson.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(
        $InventoryItemsTable.$converterlanguage.toSql(language.value),
      );
    }
    if (foil.present) {
      map['foil'] = Variable<bool>(foil.value);
    }
    if (condition.present) {
      map['condition'] = Variable<String>(
        $InventoryItemsTable.$convertercondition.toSql(condition.value),
      );
    }
    if (locationId.present) {
      map['location_id'] = Variable<int>(locationId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $InventoryItemsTable.$converterstatus.toSql(status.value),
      );
    }
    if (askingPrice.present) {
      map['asking_price'] = Variable<int>(
        $InventoryItemsTable.$converteraskingPricen.toSql(askingPrice.value),
      );
    }
    if (sellOn.present) {
      map['sell_on'] = Variable<String>(
        $InventoryItemsTable.$convertersellOn.toSql(sellOn.value),
      );
    }
    if (deckId.present) {
      map['deck_id'] = Variable<int>(deckId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryItemsCompanion(')
          ..write('id: $id, ')
          ..write('scryfallId: $scryfallId, ')
          ..write('cardName: $cardName, ')
          ..write('printJson: $printJson, ')
          ..write('language: $language, ')
          ..write('foil: $foil, ')
          ..write('condition: $condition, ')
          ..write('locationId: $locationId, ')
          ..write('page: $page, ')
          ..write('quantity: $quantity, ')
          ..write('status: $status, ')
          ..write('askingPrice: $askingPrice, ')
          ..write('sellOn: $sellOn, ')
          ..write('deckId: $deckId, ')
          ..write('notes: $notes, ')
          ..write('addedAt: $addedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DeckEntriesTable extends DeckEntries
    with TableInfo<$DeckEntriesTable, DeckEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeckEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<int> deckId = GeneratedColumn<int>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _cardNameMeta = const VerificationMeta(
    'cardName',
  );
  @override
  late final GeneratedColumn<String> cardName = GeneratedColumn<String>(
    'card_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeckSection, String> section =
      GeneratedColumn<String>(
        'section',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeckSection>($DeckEntriesTable.$convertersection);
  static const VerificationMeta _scryfallIdMeta = const VerificationMeta(
    'scryfallId',
  );
  @override
  late final GeneratedColumn<String> scryfallId = GeneratedColumn<String>(
    'scryfall_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setCodeMeta = const VerificationMeta(
    'setCode',
  );
  @override
  late final GeneratedColumn<String> setCode = GeneratedColumn<String>(
    'set_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _collectorNumberMeta = const VerificationMeta(
    'collectorNumber',
  );
  @override
  late final GeneratedColumn<String> collectorNumber = GeneratedColumn<String>(
    'collector_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _foilMeta = const VerificationMeta('foil');
  @override
  late final GeneratedColumn<bool> foil = GeneratedColumn<bool>(
    'foil',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("foil" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deckId,
    cardName,
    quantity,
    section,
    scryfallId,
    setCode,
    collectorNumber,
    foil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deck_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('card_name')) {
      context.handle(
        _cardNameMeta,
        cardName.isAcceptableOrUnknown(data['card_name']!, _cardNameMeta),
      );
    } else if (isInserting) {
      context.missing(_cardNameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('scryfall_id')) {
      context.handle(
        _scryfallIdMeta,
        scryfallId.isAcceptableOrUnknown(data['scryfall_id']!, _scryfallIdMeta),
      );
    }
    if (data.containsKey('set_code')) {
      context.handle(
        _setCodeMeta,
        setCode.isAcceptableOrUnknown(data['set_code']!, _setCodeMeta),
      );
    }
    if (data.containsKey('collector_number')) {
      context.handle(
        _collectorNumberMeta,
        collectorNumber.isAcceptableOrUnknown(
          data['collector_number']!,
          _collectorNumberMeta,
        ),
      );
    }
    if (data.containsKey('foil')) {
      context.handle(
        _foilMeta,
        foil.isAcceptableOrUnknown(data['foil']!, _foilMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeckEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deck_id'],
      )!,
      cardName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      section: $DeckEntriesTable.$convertersection.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}section'],
        )!,
      ),
      scryfallId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scryfall_id'],
      ),
      setCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_code'],
      ),
      collectorNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collector_number'],
      ),
      foil: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}foil'],
      )!,
    );
  }

  @override
  $DeckEntriesTable createAlias(String alias) {
    return $DeckEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DeckSection, String, String> $convertersection =
      const EnumNameConverter<DeckSection>(DeckSection.values);
}

class DeckEntryRow extends DataClass implements Insertable<DeckEntryRow> {
  final int id;
  final int deckId;
  final String cardName;
  final int quantity;
  final DeckSection section;
  final String? scryfallId;
  final String? setCode;
  final String? collectorNumber;
  final bool foil;
  const DeckEntryRow({
    required this.id,
    required this.deckId,
    required this.cardName,
    required this.quantity,
    required this.section,
    this.scryfallId,
    this.setCode,
    this.collectorNumber,
    required this.foil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['deck_id'] = Variable<int>(deckId);
    map['card_name'] = Variable<String>(cardName);
    map['quantity'] = Variable<int>(quantity);
    {
      map['section'] = Variable<String>(
        $DeckEntriesTable.$convertersection.toSql(section),
      );
    }
    if (!nullToAbsent || scryfallId != null) {
      map['scryfall_id'] = Variable<String>(scryfallId);
    }
    if (!nullToAbsent || setCode != null) {
      map['set_code'] = Variable<String>(setCode);
    }
    if (!nullToAbsent || collectorNumber != null) {
      map['collector_number'] = Variable<String>(collectorNumber);
    }
    map['foil'] = Variable<bool>(foil);
    return map;
  }

  DeckEntriesCompanion toCompanion(bool nullToAbsent) {
    return DeckEntriesCompanion(
      id: Value(id),
      deckId: Value(deckId),
      cardName: Value(cardName),
      quantity: Value(quantity),
      section: Value(section),
      scryfallId: scryfallId == null && nullToAbsent
          ? const Value.absent()
          : Value(scryfallId),
      setCode: setCode == null && nullToAbsent
          ? const Value.absent()
          : Value(setCode),
      collectorNumber: collectorNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(collectorNumber),
      foil: Value(foil),
    );
  }

  factory DeckEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckEntryRow(
      id: serializer.fromJson<int>(json['id']),
      deckId: serializer.fromJson<int>(json['deckId']),
      cardName: serializer.fromJson<String>(json['cardName']),
      quantity: serializer.fromJson<int>(json['quantity']),
      section: $DeckEntriesTable.$convertersection.fromJson(
        serializer.fromJson<String>(json['section']),
      ),
      scryfallId: serializer.fromJson<String?>(json['scryfallId']),
      setCode: serializer.fromJson<String?>(json['setCode']),
      collectorNumber: serializer.fromJson<String?>(json['collectorNumber']),
      foil: serializer.fromJson<bool>(json['foil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deckId': serializer.toJson<int>(deckId),
      'cardName': serializer.toJson<String>(cardName),
      'quantity': serializer.toJson<int>(quantity),
      'section': serializer.toJson<String>(
        $DeckEntriesTable.$convertersection.toJson(section),
      ),
      'scryfallId': serializer.toJson<String?>(scryfallId),
      'setCode': serializer.toJson<String?>(setCode),
      'collectorNumber': serializer.toJson<String?>(collectorNumber),
      'foil': serializer.toJson<bool>(foil),
    };
  }

  DeckEntryRow copyWith({
    int? id,
    int? deckId,
    String? cardName,
    int? quantity,
    DeckSection? section,
    Value<String?> scryfallId = const Value.absent(),
    Value<String?> setCode = const Value.absent(),
    Value<String?> collectorNumber = const Value.absent(),
    bool? foil,
  }) => DeckEntryRow(
    id: id ?? this.id,
    deckId: deckId ?? this.deckId,
    cardName: cardName ?? this.cardName,
    quantity: quantity ?? this.quantity,
    section: section ?? this.section,
    scryfallId: scryfallId.present ? scryfallId.value : this.scryfallId,
    setCode: setCode.present ? setCode.value : this.setCode,
    collectorNumber: collectorNumber.present
        ? collectorNumber.value
        : this.collectorNumber,
    foil: foil ?? this.foil,
  );
  DeckEntryRow copyWithCompanion(DeckEntriesCompanion data) {
    return DeckEntryRow(
      id: data.id.present ? data.id.value : this.id,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      cardName: data.cardName.present ? data.cardName.value : this.cardName,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      section: data.section.present ? data.section.value : this.section,
      scryfallId: data.scryfallId.present
          ? data.scryfallId.value
          : this.scryfallId,
      setCode: data.setCode.present ? data.setCode.value : this.setCode,
      collectorNumber: data.collectorNumber.present
          ? data.collectorNumber.value
          : this.collectorNumber,
      foil: data.foil.present ? data.foil.value : this.foil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckEntryRow(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('cardName: $cardName, ')
          ..write('quantity: $quantity, ')
          ..write('section: $section, ')
          ..write('scryfallId: $scryfallId, ')
          ..write('setCode: $setCode, ')
          ..write('collectorNumber: $collectorNumber, ')
          ..write('foil: $foil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deckId,
    cardName,
    quantity,
    section,
    scryfallId,
    setCode,
    collectorNumber,
    foil,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckEntryRow &&
          other.id == this.id &&
          other.deckId == this.deckId &&
          other.cardName == this.cardName &&
          other.quantity == this.quantity &&
          other.section == this.section &&
          other.scryfallId == this.scryfallId &&
          other.setCode == this.setCode &&
          other.collectorNumber == this.collectorNumber &&
          other.foil == this.foil);
}

class DeckEntriesCompanion extends UpdateCompanion<DeckEntryRow> {
  final Value<int> id;
  final Value<int> deckId;
  final Value<String> cardName;
  final Value<int> quantity;
  final Value<DeckSection> section;
  final Value<String?> scryfallId;
  final Value<String?> setCode;
  final Value<String?> collectorNumber;
  final Value<bool> foil;
  const DeckEntriesCompanion({
    this.id = const Value.absent(),
    this.deckId = const Value.absent(),
    this.cardName = const Value.absent(),
    this.quantity = const Value.absent(),
    this.section = const Value.absent(),
    this.scryfallId = const Value.absent(),
    this.setCode = const Value.absent(),
    this.collectorNumber = const Value.absent(),
    this.foil = const Value.absent(),
  });
  DeckEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int deckId,
    required String cardName,
    this.quantity = const Value.absent(),
    required DeckSection section,
    this.scryfallId = const Value.absent(),
    this.setCode = const Value.absent(),
    this.collectorNumber = const Value.absent(),
    this.foil = const Value.absent(),
  }) : deckId = Value(deckId),
       cardName = Value(cardName),
       section = Value(section);
  static Insertable<DeckEntryRow> custom({
    Expression<int>? id,
    Expression<int>? deckId,
    Expression<String>? cardName,
    Expression<int>? quantity,
    Expression<String>? section,
    Expression<String>? scryfallId,
    Expression<String>? setCode,
    Expression<String>? collectorNumber,
    Expression<bool>? foil,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deckId != null) 'deck_id': deckId,
      if (cardName != null) 'card_name': cardName,
      if (quantity != null) 'quantity': quantity,
      if (section != null) 'section': section,
      if (scryfallId != null) 'scryfall_id': scryfallId,
      if (setCode != null) 'set_code': setCode,
      if (collectorNumber != null) 'collector_number': collectorNumber,
      if (foil != null) 'foil': foil,
    });
  }

  DeckEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? deckId,
    Value<String>? cardName,
    Value<int>? quantity,
    Value<DeckSection>? section,
    Value<String?>? scryfallId,
    Value<String?>? setCode,
    Value<String?>? collectorNumber,
    Value<bool>? foil,
  }) {
    return DeckEntriesCompanion(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      cardName: cardName ?? this.cardName,
      quantity: quantity ?? this.quantity,
      section: section ?? this.section,
      scryfallId: scryfallId ?? this.scryfallId,
      setCode: setCode ?? this.setCode,
      collectorNumber: collectorNumber ?? this.collectorNumber,
      foil: foil ?? this.foil,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<int>(deckId.value);
    }
    if (cardName.present) {
      map['card_name'] = Variable<String>(cardName.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(
        $DeckEntriesTable.$convertersection.toSql(section.value),
      );
    }
    if (scryfallId.present) {
      map['scryfall_id'] = Variable<String>(scryfallId.value);
    }
    if (setCode.present) {
      map['set_code'] = Variable<String>(setCode.value);
    }
    if (collectorNumber.present) {
      map['collector_number'] = Variable<String>(collectorNumber.value);
    }
    if (foil.present) {
      map['foil'] = Variable<bool>(foil.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeckEntriesCompanion(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('cardName: $cardName, ')
          ..write('quantity: $quantity, ')
          ..write('section: $section, ')
          ..write('scryfallId: $scryfallId, ')
          ..write('setCode: $setCode, ')
          ..write('collectorNumber: $collectorNumber, ')
          ..write('foil: $foil')
          ..write(')'))
        .toString();
  }
}

class $PriceQuotesTable extends PriceQuotes
    with TableInfo<$PriceQuotesTable, PriceQuoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceQuotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PriceSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PriceSource>($PriceQuotesTable.$convertersource);
  static const VerificationMeta _cardKeyMeta = const VerificationMeta(
    'cardKey',
  );
  @override
  late final GeneratedColumn<String> cardKey = GeneratedColumn<String>(
    'card_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foilMeta = const VerificationMeta('foil');
  @override
  late final GeneratedColumn<bool> foil = GeneratedColumn<bool>(
    'foil',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("foil" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> low =
      GeneratedColumn<int>(
        'low',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($PriceQuotesTable.$converterlown);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> trend =
      GeneratedColumn<int>(
        'trend',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($PriceQuotesTable.$convertertrendn);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avgRecent =
      GeneratedColumn<int>(
        'avg_recent',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($PriceQuotesTable.$converteravgRecentn);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avg1 =
      GeneratedColumn<int>(
        'avg1',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($PriceQuotesTable.$converteravg1n);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avg7 =
      GeneratedColumn<int>(
        'avg7',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($PriceQuotesTable.$converteravg7n);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avg30 =
      GeneratedColumn<int>(
        'avg30',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($PriceQuotesTable.$converteravg30n);
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    cardKey,
    foil,
    low,
    trend,
    avgRecent,
    avg1,
    avg7,
    avg30,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_quotes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceQuoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_key')) {
      context.handle(
        _cardKeyMeta,
        cardKey.isAcceptableOrUnknown(data['card_key']!, _cardKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cardKeyMeta);
    }
    if (data.containsKey('foil')) {
      context.handle(
        _foilMeta,
        foil.isAcceptableOrUnknown(data['foil']!, _foilMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {source, cardKey, foil},
  ];
  @override
  PriceQuoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceQuoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      source: $PriceQuotesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      cardKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_key'],
      )!,
      foil: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}foil'],
      )!,
      low: $PriceQuotesTable.$converterlown.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}low'],
        ),
      ),
      trend: $PriceQuotesTable.$convertertrendn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}trend'],
        ),
      ),
      avgRecent: $PriceQuotesTable.$converteravgRecentn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg_recent'],
        ),
      ),
      avg1: $PriceQuotesTable.$converteravg1n.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg1'],
        ),
      ),
      avg7: $PriceQuotesTable.$converteravg7n.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg7'],
        ),
      ),
      avg30: $PriceQuotesTable.$converteravg30n.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg30'],
        ),
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $PriceQuotesTable createAlias(String alias) {
    return $PriceQuotesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PriceSource, String, String> $convertersource =
      const EnumNameConverter<PriceSource>(PriceSource.values);
  static TypeConverter<Money, int> $converterlow = const MoneyConverter();
  static TypeConverter<Money?, int?> $converterlown =
      NullAwareTypeConverter.wrap($converterlow);
  static TypeConverter<Money, int> $convertertrend = const MoneyConverter();
  static TypeConverter<Money?, int?> $convertertrendn =
      NullAwareTypeConverter.wrap($convertertrend);
  static TypeConverter<Money, int> $converteravgRecent = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravgRecentn =
      NullAwareTypeConverter.wrap($converteravgRecent);
  static TypeConverter<Money, int> $converteravg1 = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravg1n =
      NullAwareTypeConverter.wrap($converteravg1);
  static TypeConverter<Money, int> $converteravg7 = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravg7n =
      NullAwareTypeConverter.wrap($converteravg7);
  static TypeConverter<Money, int> $converteravg30 = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravg30n =
      NullAwareTypeConverter.wrap($converteravg30);
}

class PriceQuoteRow extends DataClass implements Insertable<PriceQuoteRow> {
  final int id;
  final PriceSource source;

  /// Chiave carta: id Scryfall, oppure `cm:<idProduct>` per il price guide.
  final String cardKey;
  final bool foil;
  final Money? low;
  final Money? trend;
  final Money? avgRecent;
  final Money? avg1;
  final Money? avg7;
  final Money? avg30;
  final DateTime fetchedAt;
  const PriceQuoteRow({
    required this.id,
    required this.source,
    required this.cardKey,
    required this.foil,
    this.low,
    this.trend,
    this.avgRecent,
    this.avg1,
    this.avg7,
    this.avg30,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['source'] = Variable<String>(
        $PriceQuotesTable.$convertersource.toSql(source),
      );
    }
    map['card_key'] = Variable<String>(cardKey);
    map['foil'] = Variable<bool>(foil);
    if (!nullToAbsent || low != null) {
      map['low'] = Variable<int>($PriceQuotesTable.$converterlown.toSql(low));
    }
    if (!nullToAbsent || trend != null) {
      map['trend'] = Variable<int>(
        $PriceQuotesTable.$convertertrendn.toSql(trend),
      );
    }
    if (!nullToAbsent || avgRecent != null) {
      map['avg_recent'] = Variable<int>(
        $PriceQuotesTable.$converteravgRecentn.toSql(avgRecent),
      );
    }
    if (!nullToAbsent || avg1 != null) {
      map['avg1'] = Variable<int>(
        $PriceQuotesTable.$converteravg1n.toSql(avg1),
      );
    }
    if (!nullToAbsent || avg7 != null) {
      map['avg7'] = Variable<int>(
        $PriceQuotesTable.$converteravg7n.toSql(avg7),
      );
    }
    if (!nullToAbsent || avg30 != null) {
      map['avg30'] = Variable<int>(
        $PriceQuotesTable.$converteravg30n.toSql(avg30),
      );
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  PriceQuotesCompanion toCompanion(bool nullToAbsent) {
    return PriceQuotesCompanion(
      id: Value(id),
      source: Value(source),
      cardKey: Value(cardKey),
      foil: Value(foil),
      low: low == null && nullToAbsent ? const Value.absent() : Value(low),
      trend: trend == null && nullToAbsent
          ? const Value.absent()
          : Value(trend),
      avgRecent: avgRecent == null && nullToAbsent
          ? const Value.absent()
          : Value(avgRecent),
      avg1: avg1 == null && nullToAbsent ? const Value.absent() : Value(avg1),
      avg7: avg7 == null && nullToAbsent ? const Value.absent() : Value(avg7),
      avg30: avg30 == null && nullToAbsent
          ? const Value.absent()
          : Value(avg30),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory PriceQuoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceQuoteRow(
      id: serializer.fromJson<int>(json['id']),
      source: $PriceQuotesTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      cardKey: serializer.fromJson<String>(json['cardKey']),
      foil: serializer.fromJson<bool>(json['foil']),
      low: serializer.fromJson<Money?>(json['low']),
      trend: serializer.fromJson<Money?>(json['trend']),
      avgRecent: serializer.fromJson<Money?>(json['avgRecent']),
      avg1: serializer.fromJson<Money?>(json['avg1']),
      avg7: serializer.fromJson<Money?>(json['avg7']),
      avg30: serializer.fromJson<Money?>(json['avg30']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<String>(
        $PriceQuotesTable.$convertersource.toJson(source),
      ),
      'cardKey': serializer.toJson<String>(cardKey),
      'foil': serializer.toJson<bool>(foil),
      'low': serializer.toJson<Money?>(low),
      'trend': serializer.toJson<Money?>(trend),
      'avgRecent': serializer.toJson<Money?>(avgRecent),
      'avg1': serializer.toJson<Money?>(avg1),
      'avg7': serializer.toJson<Money?>(avg7),
      'avg30': serializer.toJson<Money?>(avg30),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  PriceQuoteRow copyWith({
    int? id,
    PriceSource? source,
    String? cardKey,
    bool? foil,
    Value<Money?> low = const Value.absent(),
    Value<Money?> trend = const Value.absent(),
    Value<Money?> avgRecent = const Value.absent(),
    Value<Money?> avg1 = const Value.absent(),
    Value<Money?> avg7 = const Value.absent(),
    Value<Money?> avg30 = const Value.absent(),
    DateTime? fetchedAt,
  }) => PriceQuoteRow(
    id: id ?? this.id,
    source: source ?? this.source,
    cardKey: cardKey ?? this.cardKey,
    foil: foil ?? this.foil,
    low: low.present ? low.value : this.low,
    trend: trend.present ? trend.value : this.trend,
    avgRecent: avgRecent.present ? avgRecent.value : this.avgRecent,
    avg1: avg1.present ? avg1.value : this.avg1,
    avg7: avg7.present ? avg7.value : this.avg7,
    avg30: avg30.present ? avg30.value : this.avg30,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  PriceQuoteRow copyWithCompanion(PriceQuotesCompanion data) {
    return PriceQuoteRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      cardKey: data.cardKey.present ? data.cardKey.value : this.cardKey,
      foil: data.foil.present ? data.foil.value : this.foil,
      low: data.low.present ? data.low.value : this.low,
      trend: data.trend.present ? data.trend.value : this.trend,
      avgRecent: data.avgRecent.present ? data.avgRecent.value : this.avgRecent,
      avg1: data.avg1.present ? data.avg1.value : this.avg1,
      avg7: data.avg7.present ? data.avg7.value : this.avg7,
      avg30: data.avg30.present ? data.avg30.value : this.avg30,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceQuoteRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('cardKey: $cardKey, ')
          ..write('foil: $foil, ')
          ..write('low: $low, ')
          ..write('trend: $trend, ')
          ..write('avgRecent: $avgRecent, ')
          ..write('avg1: $avg1, ')
          ..write('avg7: $avg7, ')
          ..write('avg30: $avg30, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    source,
    cardKey,
    foil,
    low,
    trend,
    avgRecent,
    avg1,
    avg7,
    avg30,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceQuoteRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.cardKey == this.cardKey &&
          other.foil == this.foil &&
          other.low == this.low &&
          other.trend == this.trend &&
          other.avgRecent == this.avgRecent &&
          other.avg1 == this.avg1 &&
          other.avg7 == this.avg7 &&
          other.avg30 == this.avg30 &&
          other.fetchedAt == this.fetchedAt);
}

class PriceQuotesCompanion extends UpdateCompanion<PriceQuoteRow> {
  final Value<int> id;
  final Value<PriceSource> source;
  final Value<String> cardKey;
  final Value<bool> foil;
  final Value<Money?> low;
  final Value<Money?> trend;
  final Value<Money?> avgRecent;
  final Value<Money?> avg1;
  final Value<Money?> avg7;
  final Value<Money?> avg30;
  final Value<DateTime> fetchedAt;
  const PriceQuotesCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.cardKey = const Value.absent(),
    this.foil = const Value.absent(),
    this.low = const Value.absent(),
    this.trend = const Value.absent(),
    this.avgRecent = const Value.absent(),
    this.avg1 = const Value.absent(),
    this.avg7 = const Value.absent(),
    this.avg30 = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  PriceQuotesCompanion.insert({
    this.id = const Value.absent(),
    required PriceSource source,
    required String cardKey,
    this.foil = const Value.absent(),
    this.low = const Value.absent(),
    this.trend = const Value.absent(),
    this.avgRecent = const Value.absent(),
    this.avg1 = const Value.absent(),
    this.avg7 = const Value.absent(),
    this.avg30 = const Value.absent(),
    required DateTime fetchedAt,
  }) : source = Value(source),
       cardKey = Value(cardKey),
       fetchedAt = Value(fetchedAt);
  static Insertable<PriceQuoteRow> custom({
    Expression<int>? id,
    Expression<String>? source,
    Expression<String>? cardKey,
    Expression<bool>? foil,
    Expression<int>? low,
    Expression<int>? trend,
    Expression<int>? avgRecent,
    Expression<int>? avg1,
    Expression<int>? avg7,
    Expression<int>? avg30,
    Expression<DateTime>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (cardKey != null) 'card_key': cardKey,
      if (foil != null) 'foil': foil,
      if (low != null) 'low': low,
      if (trend != null) 'trend': trend,
      if (avgRecent != null) 'avg_recent': avgRecent,
      if (avg1 != null) 'avg1': avg1,
      if (avg7 != null) 'avg7': avg7,
      if (avg30 != null) 'avg30': avg30,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  PriceQuotesCompanion copyWith({
    Value<int>? id,
    Value<PriceSource>? source,
    Value<String>? cardKey,
    Value<bool>? foil,
    Value<Money?>? low,
    Value<Money?>? trend,
    Value<Money?>? avgRecent,
    Value<Money?>? avg1,
    Value<Money?>? avg7,
    Value<Money?>? avg30,
    Value<DateTime>? fetchedAt,
  }) {
    return PriceQuotesCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      cardKey: cardKey ?? this.cardKey,
      foil: foil ?? this.foil,
      low: low ?? this.low,
      trend: trend ?? this.trend,
      avgRecent: avgRecent ?? this.avgRecent,
      avg1: avg1 ?? this.avg1,
      avg7: avg7 ?? this.avg7,
      avg30: avg30 ?? this.avg30,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $PriceQuotesTable.$convertersource.toSql(source.value),
      );
    }
    if (cardKey.present) {
      map['card_key'] = Variable<String>(cardKey.value);
    }
    if (foil.present) {
      map['foil'] = Variable<bool>(foil.value);
    }
    if (low.present) {
      map['low'] = Variable<int>(
        $PriceQuotesTable.$converterlown.toSql(low.value),
      );
    }
    if (trend.present) {
      map['trend'] = Variable<int>(
        $PriceQuotesTable.$convertertrendn.toSql(trend.value),
      );
    }
    if (avgRecent.present) {
      map['avg_recent'] = Variable<int>(
        $PriceQuotesTable.$converteravgRecentn.toSql(avgRecent.value),
      );
    }
    if (avg1.present) {
      map['avg1'] = Variable<int>(
        $PriceQuotesTable.$converteravg1n.toSql(avg1.value),
      );
    }
    if (avg7.present) {
      map['avg7'] = Variable<int>(
        $PriceQuotesTable.$converteravg7n.toSql(avg7.value),
      );
    }
    if (avg30.present) {
      map['avg30'] = Variable<int>(
        $PriceQuotesTable.$converteravg30n.toSql(avg30.value),
      );
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceQuotesCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('cardKey: $cardKey, ')
          ..write('foil: $foil, ')
          ..write('low: $low, ')
          ..write('trend: $trend, ')
          ..write('avgRecent: $avgRecent, ')
          ..write('avg1: $avg1, ')
          ..write('avg7: $avg7, ')
          ..write('avg30: $avg30, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $CardmarketPriceGuideTable extends CardmarketPriceGuide
    with TableInfo<$CardmarketPriceGuideTable, PriceGuideRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardmarketPriceGuideTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idProductMeta = const VerificationMeta(
    'idProduct',
  );
  @override
  late final GeneratedColumn<int> idProduct = GeneratedColumn<int>(
    'id_product',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> low =
      GeneratedColumn<int>(
        'low',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$converterlown);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> trend =
      GeneratedColumn<int>(
        'trend',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$convertertrendn);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avg =
      GeneratedColumn<int>(
        'avg',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$converteravgn);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avg1 =
      GeneratedColumn<int>(
        'avg1',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$converteravg1n);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avg7 =
      GeneratedColumn<int>(
        'avg7',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$converteravg7n);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avg30 =
      GeneratedColumn<int>(
        'avg30',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$converteravg30n);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> lowFoil =
      GeneratedColumn<int>(
        'low_foil',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$converterlowFoiln);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> trendFoil =
      GeneratedColumn<int>(
        'trend_foil',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$convertertrendFoiln);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avgFoil =
      GeneratedColumn<int>(
        'avg_foil',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$converteravgFoiln);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avg1Foil =
      GeneratedColumn<int>(
        'avg1_foil',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$converteravg1Foiln);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avg7Foil =
      GeneratedColumn<int>(
        'avg7_foil',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$converteravg7Foiln);
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> avg30Foil =
      GeneratedColumn<int>(
        'avg30_foil',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($CardmarketPriceGuideTable.$converteravg30Foiln);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idProduct,
    low,
    trend,
    avg,
    avg1,
    avg7,
    avg30,
    lowFoil,
    trendFoil,
    avgFoil,
    avg1Foil,
    avg7Foil,
    avg30Foil,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cardmarket_price_guide';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceGuideRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_product')) {
      context.handle(
        _idProductMeta,
        idProduct.isAcceptableOrUnknown(data['id_product']!, _idProductMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idProduct};
  @override
  PriceGuideRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceGuideRow(
      idProduct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id_product'],
      )!,
      low: $CardmarketPriceGuideTable.$converterlown.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}low'],
        ),
      ),
      trend: $CardmarketPriceGuideTable.$convertertrendn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}trend'],
        ),
      ),
      avg: $CardmarketPriceGuideTable.$converteravgn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg'],
        ),
      ),
      avg1: $CardmarketPriceGuideTable.$converteravg1n.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg1'],
        ),
      ),
      avg7: $CardmarketPriceGuideTable.$converteravg7n.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg7'],
        ),
      ),
      avg30: $CardmarketPriceGuideTable.$converteravg30n.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg30'],
        ),
      ),
      lowFoil: $CardmarketPriceGuideTable.$converterlowFoiln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}low_foil'],
        ),
      ),
      trendFoil: $CardmarketPriceGuideTable.$convertertrendFoiln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}trend_foil'],
        ),
      ),
      avgFoil: $CardmarketPriceGuideTable.$converteravgFoiln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg_foil'],
        ),
      ),
      avg1Foil: $CardmarketPriceGuideTable.$converteravg1Foiln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg1_foil'],
        ),
      ),
      avg7Foil: $CardmarketPriceGuideTable.$converteravg7Foiln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg7_foil'],
        ),
      ),
      avg30Foil: $CardmarketPriceGuideTable.$converteravg30Foiln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}avg30_foil'],
        ),
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CardmarketPriceGuideTable createAlias(String alias) {
    return $CardmarketPriceGuideTable(attachedDatabase, alias);
  }

  static TypeConverter<Money, int> $converterlow = const MoneyConverter();
  static TypeConverter<Money?, int?> $converterlown =
      NullAwareTypeConverter.wrap($converterlow);
  static TypeConverter<Money, int> $convertertrend = const MoneyConverter();
  static TypeConverter<Money?, int?> $convertertrendn =
      NullAwareTypeConverter.wrap($convertertrend);
  static TypeConverter<Money, int> $converteravg = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravgn =
      NullAwareTypeConverter.wrap($converteravg);
  static TypeConverter<Money, int> $converteravg1 = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravg1n =
      NullAwareTypeConverter.wrap($converteravg1);
  static TypeConverter<Money, int> $converteravg7 = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravg7n =
      NullAwareTypeConverter.wrap($converteravg7);
  static TypeConverter<Money, int> $converteravg30 = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravg30n =
      NullAwareTypeConverter.wrap($converteravg30);
  static TypeConverter<Money, int> $converterlowFoil = const MoneyConverter();
  static TypeConverter<Money?, int?> $converterlowFoiln =
      NullAwareTypeConverter.wrap($converterlowFoil);
  static TypeConverter<Money, int> $convertertrendFoil = const MoneyConverter();
  static TypeConverter<Money?, int?> $convertertrendFoiln =
      NullAwareTypeConverter.wrap($convertertrendFoil);
  static TypeConverter<Money, int> $converteravgFoil = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravgFoiln =
      NullAwareTypeConverter.wrap($converteravgFoil);
  static TypeConverter<Money, int> $converteravg1Foil = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravg1Foiln =
      NullAwareTypeConverter.wrap($converteravg1Foil);
  static TypeConverter<Money, int> $converteravg7Foil = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravg7Foiln =
      NullAwareTypeConverter.wrap($converteravg7Foil);
  static TypeConverter<Money, int> $converteravg30Foil = const MoneyConverter();
  static TypeConverter<Money?, int?> $converteravg30Foiln =
      NullAwareTypeConverter.wrap($converteravg30Foil);
}

class PriceGuideRow extends DataClass implements Insertable<PriceGuideRow> {
  final int idProduct;
  final Money? low;
  final Money? trend;
  final Money? avg;
  final Money? avg1;
  final Money? avg7;
  final Money? avg30;
  final Money? lowFoil;
  final Money? trendFoil;
  final Money? avgFoil;
  final Money? avg1Foil;
  final Money? avg7Foil;
  final Money? avg30Foil;
  final DateTime updatedAt;
  const PriceGuideRow({
    required this.idProduct,
    this.low,
    this.trend,
    this.avg,
    this.avg1,
    this.avg7,
    this.avg30,
    this.lowFoil,
    this.trendFoil,
    this.avgFoil,
    this.avg1Foil,
    this.avg7Foil,
    this.avg30Foil,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id_product'] = Variable<int>(idProduct);
    if (!nullToAbsent || low != null) {
      map['low'] = Variable<int>(
        $CardmarketPriceGuideTable.$converterlown.toSql(low),
      );
    }
    if (!nullToAbsent || trend != null) {
      map['trend'] = Variable<int>(
        $CardmarketPriceGuideTable.$convertertrendn.toSql(trend),
      );
    }
    if (!nullToAbsent || avg != null) {
      map['avg'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravgn.toSql(avg),
      );
    }
    if (!nullToAbsent || avg1 != null) {
      map['avg1'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg1n.toSql(avg1),
      );
    }
    if (!nullToAbsent || avg7 != null) {
      map['avg7'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg7n.toSql(avg7),
      );
    }
    if (!nullToAbsent || avg30 != null) {
      map['avg30'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg30n.toSql(avg30),
      );
    }
    if (!nullToAbsent || lowFoil != null) {
      map['low_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$converterlowFoiln.toSql(lowFoil),
      );
    }
    if (!nullToAbsent || trendFoil != null) {
      map['trend_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$convertertrendFoiln.toSql(trendFoil),
      );
    }
    if (!nullToAbsent || avgFoil != null) {
      map['avg_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravgFoiln.toSql(avgFoil),
      );
    }
    if (!nullToAbsent || avg1Foil != null) {
      map['avg1_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg1Foiln.toSql(avg1Foil),
      );
    }
    if (!nullToAbsent || avg7Foil != null) {
      map['avg7_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg7Foiln.toSql(avg7Foil),
      );
    }
    if (!nullToAbsent || avg30Foil != null) {
      map['avg30_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg30Foiln.toSql(avg30Foil),
      );
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CardmarketPriceGuideCompanion toCompanion(bool nullToAbsent) {
    return CardmarketPriceGuideCompanion(
      idProduct: Value(idProduct),
      low: low == null && nullToAbsent ? const Value.absent() : Value(low),
      trend: trend == null && nullToAbsent
          ? const Value.absent()
          : Value(trend),
      avg: avg == null && nullToAbsent ? const Value.absent() : Value(avg),
      avg1: avg1 == null && nullToAbsent ? const Value.absent() : Value(avg1),
      avg7: avg7 == null && nullToAbsent ? const Value.absent() : Value(avg7),
      avg30: avg30 == null && nullToAbsent
          ? const Value.absent()
          : Value(avg30),
      lowFoil: lowFoil == null && nullToAbsent
          ? const Value.absent()
          : Value(lowFoil),
      trendFoil: trendFoil == null && nullToAbsent
          ? const Value.absent()
          : Value(trendFoil),
      avgFoil: avgFoil == null && nullToAbsent
          ? const Value.absent()
          : Value(avgFoil),
      avg1Foil: avg1Foil == null && nullToAbsent
          ? const Value.absent()
          : Value(avg1Foil),
      avg7Foil: avg7Foil == null && nullToAbsent
          ? const Value.absent()
          : Value(avg7Foil),
      avg30Foil: avg30Foil == null && nullToAbsent
          ? const Value.absent()
          : Value(avg30Foil),
      updatedAt: Value(updatedAt),
    );
  }

  factory PriceGuideRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceGuideRow(
      idProduct: serializer.fromJson<int>(json['idProduct']),
      low: serializer.fromJson<Money?>(json['low']),
      trend: serializer.fromJson<Money?>(json['trend']),
      avg: serializer.fromJson<Money?>(json['avg']),
      avg1: serializer.fromJson<Money?>(json['avg1']),
      avg7: serializer.fromJson<Money?>(json['avg7']),
      avg30: serializer.fromJson<Money?>(json['avg30']),
      lowFoil: serializer.fromJson<Money?>(json['lowFoil']),
      trendFoil: serializer.fromJson<Money?>(json['trendFoil']),
      avgFoil: serializer.fromJson<Money?>(json['avgFoil']),
      avg1Foil: serializer.fromJson<Money?>(json['avg1Foil']),
      avg7Foil: serializer.fromJson<Money?>(json['avg7Foil']),
      avg30Foil: serializer.fromJson<Money?>(json['avg30Foil']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idProduct': serializer.toJson<int>(idProduct),
      'low': serializer.toJson<Money?>(low),
      'trend': serializer.toJson<Money?>(trend),
      'avg': serializer.toJson<Money?>(avg),
      'avg1': serializer.toJson<Money?>(avg1),
      'avg7': serializer.toJson<Money?>(avg7),
      'avg30': serializer.toJson<Money?>(avg30),
      'lowFoil': serializer.toJson<Money?>(lowFoil),
      'trendFoil': serializer.toJson<Money?>(trendFoil),
      'avgFoil': serializer.toJson<Money?>(avgFoil),
      'avg1Foil': serializer.toJson<Money?>(avg1Foil),
      'avg7Foil': serializer.toJson<Money?>(avg7Foil),
      'avg30Foil': serializer.toJson<Money?>(avg30Foil),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PriceGuideRow copyWith({
    int? idProduct,
    Value<Money?> low = const Value.absent(),
    Value<Money?> trend = const Value.absent(),
    Value<Money?> avg = const Value.absent(),
    Value<Money?> avg1 = const Value.absent(),
    Value<Money?> avg7 = const Value.absent(),
    Value<Money?> avg30 = const Value.absent(),
    Value<Money?> lowFoil = const Value.absent(),
    Value<Money?> trendFoil = const Value.absent(),
    Value<Money?> avgFoil = const Value.absent(),
    Value<Money?> avg1Foil = const Value.absent(),
    Value<Money?> avg7Foil = const Value.absent(),
    Value<Money?> avg30Foil = const Value.absent(),
    DateTime? updatedAt,
  }) => PriceGuideRow(
    idProduct: idProduct ?? this.idProduct,
    low: low.present ? low.value : this.low,
    trend: trend.present ? trend.value : this.trend,
    avg: avg.present ? avg.value : this.avg,
    avg1: avg1.present ? avg1.value : this.avg1,
    avg7: avg7.present ? avg7.value : this.avg7,
    avg30: avg30.present ? avg30.value : this.avg30,
    lowFoil: lowFoil.present ? lowFoil.value : this.lowFoil,
    trendFoil: trendFoil.present ? trendFoil.value : this.trendFoil,
    avgFoil: avgFoil.present ? avgFoil.value : this.avgFoil,
    avg1Foil: avg1Foil.present ? avg1Foil.value : this.avg1Foil,
    avg7Foil: avg7Foil.present ? avg7Foil.value : this.avg7Foil,
    avg30Foil: avg30Foil.present ? avg30Foil.value : this.avg30Foil,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PriceGuideRow copyWithCompanion(CardmarketPriceGuideCompanion data) {
    return PriceGuideRow(
      idProduct: data.idProduct.present ? data.idProduct.value : this.idProduct,
      low: data.low.present ? data.low.value : this.low,
      trend: data.trend.present ? data.trend.value : this.trend,
      avg: data.avg.present ? data.avg.value : this.avg,
      avg1: data.avg1.present ? data.avg1.value : this.avg1,
      avg7: data.avg7.present ? data.avg7.value : this.avg7,
      avg30: data.avg30.present ? data.avg30.value : this.avg30,
      lowFoil: data.lowFoil.present ? data.lowFoil.value : this.lowFoil,
      trendFoil: data.trendFoil.present ? data.trendFoil.value : this.trendFoil,
      avgFoil: data.avgFoil.present ? data.avgFoil.value : this.avgFoil,
      avg1Foil: data.avg1Foil.present ? data.avg1Foil.value : this.avg1Foil,
      avg7Foil: data.avg7Foil.present ? data.avg7Foil.value : this.avg7Foil,
      avg30Foil: data.avg30Foil.present ? data.avg30Foil.value : this.avg30Foil,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceGuideRow(')
          ..write('idProduct: $idProduct, ')
          ..write('low: $low, ')
          ..write('trend: $trend, ')
          ..write('avg: $avg, ')
          ..write('avg1: $avg1, ')
          ..write('avg7: $avg7, ')
          ..write('avg30: $avg30, ')
          ..write('lowFoil: $lowFoil, ')
          ..write('trendFoil: $trendFoil, ')
          ..write('avgFoil: $avgFoil, ')
          ..write('avg1Foil: $avg1Foil, ')
          ..write('avg7Foil: $avg7Foil, ')
          ..write('avg30Foil: $avg30Foil, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idProduct,
    low,
    trend,
    avg,
    avg1,
    avg7,
    avg30,
    lowFoil,
    trendFoil,
    avgFoil,
    avg1Foil,
    avg7Foil,
    avg30Foil,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceGuideRow &&
          other.idProduct == this.idProduct &&
          other.low == this.low &&
          other.trend == this.trend &&
          other.avg == this.avg &&
          other.avg1 == this.avg1 &&
          other.avg7 == this.avg7 &&
          other.avg30 == this.avg30 &&
          other.lowFoil == this.lowFoil &&
          other.trendFoil == this.trendFoil &&
          other.avgFoil == this.avgFoil &&
          other.avg1Foil == this.avg1Foil &&
          other.avg7Foil == this.avg7Foil &&
          other.avg30Foil == this.avg30Foil &&
          other.updatedAt == this.updatedAt);
}

class CardmarketPriceGuideCompanion extends UpdateCompanion<PriceGuideRow> {
  final Value<int> idProduct;
  final Value<Money?> low;
  final Value<Money?> trend;
  final Value<Money?> avg;
  final Value<Money?> avg1;
  final Value<Money?> avg7;
  final Value<Money?> avg30;
  final Value<Money?> lowFoil;
  final Value<Money?> trendFoil;
  final Value<Money?> avgFoil;
  final Value<Money?> avg1Foil;
  final Value<Money?> avg7Foil;
  final Value<Money?> avg30Foil;
  final Value<DateTime> updatedAt;
  const CardmarketPriceGuideCompanion({
    this.idProduct = const Value.absent(),
    this.low = const Value.absent(),
    this.trend = const Value.absent(),
    this.avg = const Value.absent(),
    this.avg1 = const Value.absent(),
    this.avg7 = const Value.absent(),
    this.avg30 = const Value.absent(),
    this.lowFoil = const Value.absent(),
    this.trendFoil = const Value.absent(),
    this.avgFoil = const Value.absent(),
    this.avg1Foil = const Value.absent(),
    this.avg7Foil = const Value.absent(),
    this.avg30Foil = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CardmarketPriceGuideCompanion.insert({
    this.idProduct = const Value.absent(),
    this.low = const Value.absent(),
    this.trend = const Value.absent(),
    this.avg = const Value.absent(),
    this.avg1 = const Value.absent(),
    this.avg7 = const Value.absent(),
    this.avg30 = const Value.absent(),
    this.lowFoil = const Value.absent(),
    this.trendFoil = const Value.absent(),
    this.avgFoil = const Value.absent(),
    this.avg1Foil = const Value.absent(),
    this.avg7Foil = const Value.absent(),
    this.avg30Foil = const Value.absent(),
    required DateTime updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<PriceGuideRow> custom({
    Expression<int>? idProduct,
    Expression<int>? low,
    Expression<int>? trend,
    Expression<int>? avg,
    Expression<int>? avg1,
    Expression<int>? avg7,
    Expression<int>? avg30,
    Expression<int>? lowFoil,
    Expression<int>? trendFoil,
    Expression<int>? avgFoil,
    Expression<int>? avg1Foil,
    Expression<int>? avg7Foil,
    Expression<int>? avg30Foil,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (idProduct != null) 'id_product': idProduct,
      if (low != null) 'low': low,
      if (trend != null) 'trend': trend,
      if (avg != null) 'avg': avg,
      if (avg1 != null) 'avg1': avg1,
      if (avg7 != null) 'avg7': avg7,
      if (avg30 != null) 'avg30': avg30,
      if (lowFoil != null) 'low_foil': lowFoil,
      if (trendFoil != null) 'trend_foil': trendFoil,
      if (avgFoil != null) 'avg_foil': avgFoil,
      if (avg1Foil != null) 'avg1_foil': avg1Foil,
      if (avg7Foil != null) 'avg7_foil': avg7Foil,
      if (avg30Foil != null) 'avg30_foil': avg30Foil,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CardmarketPriceGuideCompanion copyWith({
    Value<int>? idProduct,
    Value<Money?>? low,
    Value<Money?>? trend,
    Value<Money?>? avg,
    Value<Money?>? avg1,
    Value<Money?>? avg7,
    Value<Money?>? avg30,
    Value<Money?>? lowFoil,
    Value<Money?>? trendFoil,
    Value<Money?>? avgFoil,
    Value<Money?>? avg1Foil,
    Value<Money?>? avg7Foil,
    Value<Money?>? avg30Foil,
    Value<DateTime>? updatedAt,
  }) {
    return CardmarketPriceGuideCompanion(
      idProduct: idProduct ?? this.idProduct,
      low: low ?? this.low,
      trend: trend ?? this.trend,
      avg: avg ?? this.avg,
      avg1: avg1 ?? this.avg1,
      avg7: avg7 ?? this.avg7,
      avg30: avg30 ?? this.avg30,
      lowFoil: lowFoil ?? this.lowFoil,
      trendFoil: trendFoil ?? this.trendFoil,
      avgFoil: avgFoil ?? this.avgFoil,
      avg1Foil: avg1Foil ?? this.avg1Foil,
      avg7Foil: avg7Foil ?? this.avg7Foil,
      avg30Foil: avg30Foil ?? this.avg30Foil,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idProduct.present) {
      map['id_product'] = Variable<int>(idProduct.value);
    }
    if (low.present) {
      map['low'] = Variable<int>(
        $CardmarketPriceGuideTable.$converterlown.toSql(low.value),
      );
    }
    if (trend.present) {
      map['trend'] = Variable<int>(
        $CardmarketPriceGuideTable.$convertertrendn.toSql(trend.value),
      );
    }
    if (avg.present) {
      map['avg'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravgn.toSql(avg.value),
      );
    }
    if (avg1.present) {
      map['avg1'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg1n.toSql(avg1.value),
      );
    }
    if (avg7.present) {
      map['avg7'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg7n.toSql(avg7.value),
      );
    }
    if (avg30.present) {
      map['avg30'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg30n.toSql(avg30.value),
      );
    }
    if (lowFoil.present) {
      map['low_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$converterlowFoiln.toSql(lowFoil.value),
      );
    }
    if (trendFoil.present) {
      map['trend_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$convertertrendFoiln.toSql(trendFoil.value),
      );
    }
    if (avgFoil.present) {
      map['avg_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravgFoiln.toSql(avgFoil.value),
      );
    }
    if (avg1Foil.present) {
      map['avg1_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg1Foiln.toSql(avg1Foil.value),
      );
    }
    if (avg7Foil.present) {
      map['avg7_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg7Foiln.toSql(avg7Foil.value),
      );
    }
    if (avg30Foil.present) {
      map['avg30_foil'] = Variable<int>(
        $CardmarketPriceGuideTable.$converteravg30Foiln.toSql(avg30Foil.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardmarketPriceGuideCompanion(')
          ..write('idProduct: $idProduct, ')
          ..write('low: $low, ')
          ..write('trend: $trend, ')
          ..write('avg: $avg, ')
          ..write('avg1: $avg1, ')
          ..write('avg7: $avg7, ')
          ..write('avg30: $avg30, ')
          ..write('lowFoil: $lowFoil, ')
          ..write('trendFoil: $trendFoil, ')
          ..write('avgFoil: $avgFoil, ')
          ..write('avg1Foil: $avg1Foil, ')
          ..write('avg7Foil: $avg7Foil, ')
          ..write('avg30Foil: $avg30Foil, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MarketplaceFeesTable extends MarketplaceFees
    with TableInfo<$MarketplaceFeesTable, MarketplaceFeeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MarketplaceFeesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<Marketplace, String> marketplace =
      GeneratedColumn<String>(
        'marketplace',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Marketplace>($MarketplaceFeesTable.$convertermarketplace);
  static const VerificationMeta _percentBpMeta = const VerificationMeta(
    'percentBp',
  );
  @override
  late final GeneratedColumn<int> percentBp = GeneratedColumn<int>(
    'percent_bp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Money, int> fixedFee =
      GeneratedColumn<int>(
        'fixed_fee',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<Money>($MarketplaceFeesTable.$converterfixedFee);
  @override
  late final GeneratedColumnWithTypeConverter<Money, int> minFee =
      GeneratedColumn<int>(
        'min_fee',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<Money>($MarketplaceFeesTable.$converterminFee);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    marketplace,
    percentBp,
    fixedFee,
    minFee,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'marketplace_fees';
  @override
  VerificationContext validateIntegrity(
    Insertable<MarketplaceFeeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('percent_bp')) {
      context.handle(
        _percentBpMeta,
        percentBp.isAcceptableOrUnknown(data['percent_bp']!, _percentBpMeta),
      );
    } else if (isInserting) {
      context.missing(_percentBpMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {marketplace};
  @override
  MarketplaceFeeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MarketplaceFeeRow(
      marketplace: $MarketplaceFeesTable.$convertermarketplace.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}marketplace'],
        )!,
      ),
      percentBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent_bp'],
      )!,
      fixedFee: $MarketplaceFeesTable.$converterfixedFee.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}fixed_fee'],
        )!,
      ),
      minFee: $MarketplaceFeesTable.$converterminFee.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}min_fee'],
        )!,
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MarketplaceFeesTable createAlias(String alias) {
    return $MarketplaceFeesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Marketplace, String, String> $convertermarketplace =
      const EnumNameConverter<Marketplace>(Marketplace.values);
  static TypeConverter<Money, int> $converterfixedFee = const MoneyConverter();
  static TypeConverter<Money, int> $converterminFee = const MoneyConverter();
}

class MarketplaceFeeRow extends DataClass
    implements Insertable<MarketplaceFeeRow> {
  final Marketplace marketplace;
  final int percentBp;
  final Money fixedFee;
  final Money minFee;
  final DateTime updatedAt;
  const MarketplaceFeeRow({
    required this.marketplace,
    required this.percentBp,
    required this.fixedFee,
    required this.minFee,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['marketplace'] = Variable<String>(
        $MarketplaceFeesTable.$convertermarketplace.toSql(marketplace),
      );
    }
    map['percent_bp'] = Variable<int>(percentBp);
    {
      map['fixed_fee'] = Variable<int>(
        $MarketplaceFeesTable.$converterfixedFee.toSql(fixedFee),
      );
    }
    {
      map['min_fee'] = Variable<int>(
        $MarketplaceFeesTable.$converterminFee.toSql(minFee),
      );
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MarketplaceFeesCompanion toCompanion(bool nullToAbsent) {
    return MarketplaceFeesCompanion(
      marketplace: Value(marketplace),
      percentBp: Value(percentBp),
      fixedFee: Value(fixedFee),
      minFee: Value(minFee),
      updatedAt: Value(updatedAt),
    );
  }

  factory MarketplaceFeeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MarketplaceFeeRow(
      marketplace: $MarketplaceFeesTable.$convertermarketplace.fromJson(
        serializer.fromJson<String>(json['marketplace']),
      ),
      percentBp: serializer.fromJson<int>(json['percentBp']),
      fixedFee: serializer.fromJson<Money>(json['fixedFee']),
      minFee: serializer.fromJson<Money>(json['minFee']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'marketplace': serializer.toJson<String>(
        $MarketplaceFeesTable.$convertermarketplace.toJson(marketplace),
      ),
      'percentBp': serializer.toJson<int>(percentBp),
      'fixedFee': serializer.toJson<Money>(fixedFee),
      'minFee': serializer.toJson<Money>(minFee),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MarketplaceFeeRow copyWith({
    Marketplace? marketplace,
    int? percentBp,
    Money? fixedFee,
    Money? minFee,
    DateTime? updatedAt,
  }) => MarketplaceFeeRow(
    marketplace: marketplace ?? this.marketplace,
    percentBp: percentBp ?? this.percentBp,
    fixedFee: fixedFee ?? this.fixedFee,
    minFee: minFee ?? this.minFee,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MarketplaceFeeRow copyWithCompanion(MarketplaceFeesCompanion data) {
    return MarketplaceFeeRow(
      marketplace: data.marketplace.present
          ? data.marketplace.value
          : this.marketplace,
      percentBp: data.percentBp.present ? data.percentBp.value : this.percentBp,
      fixedFee: data.fixedFee.present ? data.fixedFee.value : this.fixedFee,
      minFee: data.minFee.present ? data.minFee.value : this.minFee,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MarketplaceFeeRow(')
          ..write('marketplace: $marketplace, ')
          ..write('percentBp: $percentBp, ')
          ..write('fixedFee: $fixedFee, ')
          ..write('minFee: $minFee, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(marketplace, percentBp, fixedFee, minFee, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MarketplaceFeeRow &&
          other.marketplace == this.marketplace &&
          other.percentBp == this.percentBp &&
          other.fixedFee == this.fixedFee &&
          other.minFee == this.minFee &&
          other.updatedAt == this.updatedAt);
}

class MarketplaceFeesCompanion extends UpdateCompanion<MarketplaceFeeRow> {
  final Value<Marketplace> marketplace;
  final Value<int> percentBp;
  final Value<Money> fixedFee;
  final Value<Money> minFee;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MarketplaceFeesCompanion({
    this.marketplace = const Value.absent(),
    this.percentBp = const Value.absent(),
    this.fixedFee = const Value.absent(),
    this.minFee = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MarketplaceFeesCompanion.insert({
    required Marketplace marketplace,
    required int percentBp,
    this.fixedFee = const Value.absent(),
    this.minFee = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : marketplace = Value(marketplace),
       percentBp = Value(percentBp),
       updatedAt = Value(updatedAt);
  static Insertable<MarketplaceFeeRow> custom({
    Expression<String>? marketplace,
    Expression<int>? percentBp,
    Expression<int>? fixedFee,
    Expression<int>? minFee,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (marketplace != null) 'marketplace': marketplace,
      if (percentBp != null) 'percent_bp': percentBp,
      if (fixedFee != null) 'fixed_fee': fixedFee,
      if (minFee != null) 'min_fee': minFee,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MarketplaceFeesCompanion copyWith({
    Value<Marketplace>? marketplace,
    Value<int>? percentBp,
    Value<Money>? fixedFee,
    Value<Money>? minFee,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MarketplaceFeesCompanion(
      marketplace: marketplace ?? this.marketplace,
      percentBp: percentBp ?? this.percentBp,
      fixedFee: fixedFee ?? this.fixedFee,
      minFee: minFee ?? this.minFee,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (marketplace.present) {
      map['marketplace'] = Variable<String>(
        $MarketplaceFeesTable.$convertermarketplace.toSql(marketplace.value),
      );
    }
    if (percentBp.present) {
      map['percent_bp'] = Variable<int>(percentBp.value);
    }
    if (fixedFee.present) {
      map['fixed_fee'] = Variable<int>(
        $MarketplaceFeesTable.$converterfixedFee.toSql(fixedFee.value),
      );
    }
    if (minFee.present) {
      map['min_fee'] = Variable<int>(
        $MarketplaceFeesTable.$converterminFee.toSql(minFee.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarketplaceFeesCompanion(')
          ..write('marketplace: $marketplace, ')
          ..write('percentBp: $percentBp, ')
          ..write('fixedFee: $fixedFee, ')
          ..write('minFee: $minFee, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListingsTable extends Listings
    with TableInfo<$ListingsTable, ListingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _inventoryItemIdMeta = const VerificationMeta(
    'inventoryItemId',
  );
  @override
  late final GeneratedColumn<int> inventoryItemId = GeneratedColumn<int>(
    'inventory_item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventory_items (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Marketplace, String> marketplace =
      GeneratedColumn<String>(
        'marketplace',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Marketplace>($ListingsTable.$convertermarketplace);
  @override
  late final GeneratedColumnWithTypeConverter<Money, int> price =
      GeneratedColumn<int>(
        'price',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<Money>($ListingsTable.$converterprice);
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ListingStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ListingStatus>($ListingsTable.$converterstatus);
  static const VerificationMeta _externalIdMeta = const VerificationMeta(
    'externalId',
  );
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    inventoryItemId,
    marketplace,
    price,
    quantity,
    status,
    externalId,
    payloadJson,
    errorMessage,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'listings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('inventory_item_id')) {
      context.handle(
        _inventoryItemIdMeta,
        inventoryItemId.isAcceptableOrUnknown(
          data['inventory_item_id']!,
          _inventoryItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inventoryItemIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('external_id')) {
      context.handle(
        _externalIdMeta,
        externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      inventoryItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}inventory_item_id'],
      )!,
      marketplace: $ListingsTable.$convertermarketplace.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}marketplace'],
        )!,
      ),
      price: $ListingsTable.$converterprice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}price'],
        )!,
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      status: $ListingsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      externalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_id'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      ),
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ListingsTable createAlias(String alias) {
    return $ListingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Marketplace, String, String> $convertermarketplace =
      const EnumNameConverter<Marketplace>(Marketplace.values);
  static TypeConverter<Money, int> $converterprice = const MoneyConverter();
  static JsonTypeConverter2<ListingStatus, String, String> $converterstatus =
      const EnumNameConverter<ListingStatus>(ListingStatus.values);
}

class ListingRow extends DataClass implements Insertable<ListingRow> {
  final int id;
  final int inventoryItemId;
  final Marketplace marketplace;
  final Money price;
  final int quantity;
  final ListingStatus status;
  final String? externalId;

  /// Payload inviato (dry-run / pubblicazione), per debug.
  final String? payloadJson;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ListingRow({
    required this.id,
    required this.inventoryItemId,
    required this.marketplace,
    required this.price,
    required this.quantity,
    required this.status,
    this.externalId,
    this.payloadJson,
    this.errorMessage,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['inventory_item_id'] = Variable<int>(inventoryItemId);
    {
      map['marketplace'] = Variable<String>(
        $ListingsTable.$convertermarketplace.toSql(marketplace),
      );
    }
    {
      map['price'] = Variable<int>($ListingsTable.$converterprice.toSql(price));
    }
    map['quantity'] = Variable<int>(quantity);
    {
      map['status'] = Variable<String>(
        $ListingsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || externalId != null) {
      map['external_id'] = Variable<String>(externalId);
    }
    if (!nullToAbsent || payloadJson != null) {
      map['payload_json'] = Variable<String>(payloadJson);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ListingsCompanion toCompanion(bool nullToAbsent) {
    return ListingsCompanion(
      id: Value(id),
      inventoryItemId: Value(inventoryItemId),
      marketplace: Value(marketplace),
      price: Value(price),
      quantity: Value(quantity),
      status: Value(status),
      externalId: externalId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalId),
      payloadJson: payloadJson == null && nullToAbsent
          ? const Value.absent()
          : Value(payloadJson),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ListingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListingRow(
      id: serializer.fromJson<int>(json['id']),
      inventoryItemId: serializer.fromJson<int>(json['inventoryItemId']),
      marketplace: $ListingsTable.$convertermarketplace.fromJson(
        serializer.fromJson<String>(json['marketplace']),
      ),
      price: serializer.fromJson<Money>(json['price']),
      quantity: serializer.fromJson<int>(json['quantity']),
      status: $ListingsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      externalId: serializer.fromJson<String?>(json['externalId']),
      payloadJson: serializer.fromJson<String?>(json['payloadJson']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'inventoryItemId': serializer.toJson<int>(inventoryItemId),
      'marketplace': serializer.toJson<String>(
        $ListingsTable.$convertermarketplace.toJson(marketplace),
      ),
      'price': serializer.toJson<Money>(price),
      'quantity': serializer.toJson<int>(quantity),
      'status': serializer.toJson<String>(
        $ListingsTable.$converterstatus.toJson(status),
      ),
      'externalId': serializer.toJson<String?>(externalId),
      'payloadJson': serializer.toJson<String?>(payloadJson),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ListingRow copyWith({
    int? id,
    int? inventoryItemId,
    Marketplace? marketplace,
    Money? price,
    int? quantity,
    ListingStatus? status,
    Value<String?> externalId = const Value.absent(),
    Value<String?> payloadJson = const Value.absent(),
    Value<String?> errorMessage = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ListingRow(
    id: id ?? this.id,
    inventoryItemId: inventoryItemId ?? this.inventoryItemId,
    marketplace: marketplace ?? this.marketplace,
    price: price ?? this.price,
    quantity: quantity ?? this.quantity,
    status: status ?? this.status,
    externalId: externalId.present ? externalId.value : this.externalId,
    payloadJson: payloadJson.present ? payloadJson.value : this.payloadJson,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ListingRow copyWithCompanion(ListingsCompanion data) {
    return ListingRow(
      id: data.id.present ? data.id.value : this.id,
      inventoryItemId: data.inventoryItemId.present
          ? data.inventoryItemId.value
          : this.inventoryItemId,
      marketplace: data.marketplace.present
          ? data.marketplace.value
          : this.marketplace,
      price: data.price.present ? data.price.value : this.price,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      status: data.status.present ? data.status.value : this.status,
      externalId: data.externalId.present
          ? data.externalId.value
          : this.externalId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListingRow(')
          ..write('id: $id, ')
          ..write('inventoryItemId: $inventoryItemId, ')
          ..write('marketplace: $marketplace, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('status: $status, ')
          ..write('externalId: $externalId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    inventoryItemId,
    marketplace,
    price,
    quantity,
    status,
    externalId,
    payloadJson,
    errorMessage,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListingRow &&
          other.id == this.id &&
          other.inventoryItemId == this.inventoryItemId &&
          other.marketplace == this.marketplace &&
          other.price == this.price &&
          other.quantity == this.quantity &&
          other.status == this.status &&
          other.externalId == this.externalId &&
          other.payloadJson == this.payloadJson &&
          other.errorMessage == this.errorMessage &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ListingsCompanion extends UpdateCompanion<ListingRow> {
  final Value<int> id;
  final Value<int> inventoryItemId;
  final Value<Marketplace> marketplace;
  final Value<Money> price;
  final Value<int> quantity;
  final Value<ListingStatus> status;
  final Value<String?> externalId;
  final Value<String?> payloadJson;
  final Value<String?> errorMessage;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ListingsCompanion({
    this.id = const Value.absent(),
    this.inventoryItemId = const Value.absent(),
    this.marketplace = const Value.absent(),
    this.price = const Value.absent(),
    this.quantity = const Value.absent(),
    this.status = const Value.absent(),
    this.externalId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ListingsCompanion.insert({
    this.id = const Value.absent(),
    required int inventoryItemId,
    required Marketplace marketplace,
    required Money price,
    this.quantity = const Value.absent(),
    required ListingStatus status,
    this.externalId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.errorMessage = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : inventoryItemId = Value(inventoryItemId),
       marketplace = Value(marketplace),
       price = Value(price),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ListingRow> custom({
    Expression<int>? id,
    Expression<int>? inventoryItemId,
    Expression<String>? marketplace,
    Expression<int>? price,
    Expression<int>? quantity,
    Expression<String>? status,
    Expression<String>? externalId,
    Expression<String>? payloadJson,
    Expression<String>? errorMessage,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (inventoryItemId != null) 'inventory_item_id': inventoryItemId,
      if (marketplace != null) 'marketplace': marketplace,
      if (price != null) 'price': price,
      if (quantity != null) 'quantity': quantity,
      if (status != null) 'status': status,
      if (externalId != null) 'external_id': externalId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (errorMessage != null) 'error_message': errorMessage,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ListingsCompanion copyWith({
    Value<int>? id,
    Value<int>? inventoryItemId,
    Value<Marketplace>? marketplace,
    Value<Money>? price,
    Value<int>? quantity,
    Value<ListingStatus>? status,
    Value<String?>? externalId,
    Value<String?>? payloadJson,
    Value<String?>? errorMessage,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ListingsCompanion(
      id: id ?? this.id,
      inventoryItemId: inventoryItemId ?? this.inventoryItemId,
      marketplace: marketplace ?? this.marketplace,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
      externalId: externalId ?? this.externalId,
      payloadJson: payloadJson ?? this.payloadJson,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (inventoryItemId.present) {
      map['inventory_item_id'] = Variable<int>(inventoryItemId.value);
    }
    if (marketplace.present) {
      map['marketplace'] = Variable<String>(
        $ListingsTable.$convertermarketplace.toSql(marketplace.value),
      );
    }
    if (price.present) {
      map['price'] = Variable<int>(
        $ListingsTable.$converterprice.toSql(price.value),
      );
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ListingsTable.$converterstatus.toSql(status.value),
      );
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListingsCompanion(')
          ..write('id: $id, ')
          ..write('inventoryItemId: $inventoryItemId, ')
          ..write('marketplace: $marketplace, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('status: $status, ')
          ..write('externalId: $externalId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SaleEventsTable extends SaleEvents
    with TableInfo<$SaleEventsTable, SaleEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Marketplace, String> marketplace =
      GeneratedColumn<String>(
        'marketplace',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Marketplace>($SaleEventsTable.$convertermarketplace);
  static const VerificationMeta _externalOrderIdMeta = const VerificationMeta(
    'externalOrderId',
  );
  @override
  late final GeneratedColumn<String> externalOrderId = GeneratedColumn<String>(
    'external_order_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _inventoryItemIdMeta = const VerificationMeta(
    'inventoryItemId',
  );
  @override
  late final GeneratedColumn<int> inventoryItemId = GeneratedColumn<int>(
    'inventory_item_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES inventory_items (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _cardNameMeta = const VerificationMeta(
    'cardName',
  );
  @override
  late final GeneratedColumn<String> cardName = GeneratedColumn<String>(
    'card_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Money?, int> unitPrice =
      GeneratedColumn<int>(
        'unit_price',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Money?>($SaleEventsTable.$converterunitPricen);
  static const VerificationMeta _soldAtMeta = const VerificationMeta('soldAt');
  @override
  late final GeneratedColumn<DateTime> soldAt = GeneratedColumn<DateTime>(
    'sold_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolvedMeta = const VerificationMeta(
    'resolved',
  );
  @override
  late final GeneratedColumn<bool> resolved = GeneratedColumn<bool>(
    'resolved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("resolved" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _resolvedAtMeta = const VerificationMeta(
    'resolvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> resolvedAt = GeneratedColumn<DateTime>(
    'resolved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    marketplace,
    externalOrderId,
    inventoryItemId,
    cardName,
    quantity,
    unitPrice,
    soldAt,
    resolved,
    resolvedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('external_order_id')) {
      context.handle(
        _externalOrderIdMeta,
        externalOrderId.isAcceptableOrUnknown(
          data['external_order_id']!,
          _externalOrderIdMeta,
        ),
      );
    }
    if (data.containsKey('inventory_item_id')) {
      context.handle(
        _inventoryItemIdMeta,
        inventoryItemId.isAcceptableOrUnknown(
          data['inventory_item_id']!,
          _inventoryItemIdMeta,
        ),
      );
    }
    if (data.containsKey('card_name')) {
      context.handle(
        _cardNameMeta,
        cardName.isAcceptableOrUnknown(data['card_name']!, _cardNameMeta),
      );
    } else if (isInserting) {
      context.missing(_cardNameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('sold_at')) {
      context.handle(
        _soldAtMeta,
        soldAt.isAcceptableOrUnknown(data['sold_at']!, _soldAtMeta),
      );
    } else if (isInserting) {
      context.missing(_soldAtMeta);
    }
    if (data.containsKey('resolved')) {
      context.handle(
        _resolvedMeta,
        resolved.isAcceptableOrUnknown(data['resolved']!, _resolvedMeta),
      );
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
        _resolvedAtMeta,
        resolvedAt.isAcceptableOrUnknown(data['resolved_at']!, _resolvedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      marketplace: $SaleEventsTable.$convertermarketplace.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}marketplace'],
        )!,
      ),
      externalOrderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_order_id'],
      ),
      inventoryItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}inventory_item_id'],
      ),
      cardName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      unitPrice: $SaleEventsTable.$converterunitPricen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}unit_price'],
        ),
      ),
      soldAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sold_at'],
      )!,
      resolved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}resolved'],
      )!,
      resolvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}resolved_at'],
      ),
    );
  }

  @override
  $SaleEventsTable createAlias(String alias) {
    return $SaleEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Marketplace, String, String> $convertermarketplace =
      const EnumNameConverter<Marketplace>(Marketplace.values);
  static TypeConverter<Money, int> $converterunitPrice = const MoneyConverter();
  static TypeConverter<Money?, int?> $converterunitPricen =
      NullAwareTypeConverter.wrap($converterunitPrice);
}

class SaleEventRow extends DataClass implements Insertable<SaleEventRow> {
  final int id;
  final Marketplace marketplace;
  final String? externalOrderId;
  final int? inventoryItemId;
  final String cardName;
  final int quantity;
  final Money? unitPrice;
  final DateTime soldAt;
  final bool resolved;
  final DateTime? resolvedAt;
  const SaleEventRow({
    required this.id,
    required this.marketplace,
    this.externalOrderId,
    this.inventoryItemId,
    required this.cardName,
    required this.quantity,
    this.unitPrice,
    required this.soldAt,
    required this.resolved,
    this.resolvedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['marketplace'] = Variable<String>(
        $SaleEventsTable.$convertermarketplace.toSql(marketplace),
      );
    }
    if (!nullToAbsent || externalOrderId != null) {
      map['external_order_id'] = Variable<String>(externalOrderId);
    }
    if (!nullToAbsent || inventoryItemId != null) {
      map['inventory_item_id'] = Variable<int>(inventoryItemId);
    }
    map['card_name'] = Variable<String>(cardName);
    map['quantity'] = Variable<int>(quantity);
    if (!nullToAbsent || unitPrice != null) {
      map['unit_price'] = Variable<int>(
        $SaleEventsTable.$converterunitPricen.toSql(unitPrice),
      );
    }
    map['sold_at'] = Variable<DateTime>(soldAt);
    map['resolved'] = Variable<bool>(resolved);
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt);
    }
    return map;
  }

  SaleEventsCompanion toCompanion(bool nullToAbsent) {
    return SaleEventsCompanion(
      id: Value(id),
      marketplace: Value(marketplace),
      externalOrderId: externalOrderId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalOrderId),
      inventoryItemId: inventoryItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(inventoryItemId),
      cardName: Value(cardName),
      quantity: Value(quantity),
      unitPrice: unitPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(unitPrice),
      soldAt: Value(soldAt),
      resolved: Value(resolved),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
    );
  }

  factory SaleEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleEventRow(
      id: serializer.fromJson<int>(json['id']),
      marketplace: $SaleEventsTable.$convertermarketplace.fromJson(
        serializer.fromJson<String>(json['marketplace']),
      ),
      externalOrderId: serializer.fromJson<String?>(json['externalOrderId']),
      inventoryItemId: serializer.fromJson<int?>(json['inventoryItemId']),
      cardName: serializer.fromJson<String>(json['cardName']),
      quantity: serializer.fromJson<int>(json['quantity']),
      unitPrice: serializer.fromJson<Money?>(json['unitPrice']),
      soldAt: serializer.fromJson<DateTime>(json['soldAt']),
      resolved: serializer.fromJson<bool>(json['resolved']),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'marketplace': serializer.toJson<String>(
        $SaleEventsTable.$convertermarketplace.toJson(marketplace),
      ),
      'externalOrderId': serializer.toJson<String?>(externalOrderId),
      'inventoryItemId': serializer.toJson<int?>(inventoryItemId),
      'cardName': serializer.toJson<String>(cardName),
      'quantity': serializer.toJson<int>(quantity),
      'unitPrice': serializer.toJson<Money?>(unitPrice),
      'soldAt': serializer.toJson<DateTime>(soldAt),
      'resolved': serializer.toJson<bool>(resolved),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
    };
  }

  SaleEventRow copyWith({
    int? id,
    Marketplace? marketplace,
    Value<String?> externalOrderId = const Value.absent(),
    Value<int?> inventoryItemId = const Value.absent(),
    String? cardName,
    int? quantity,
    Value<Money?> unitPrice = const Value.absent(),
    DateTime? soldAt,
    bool? resolved,
    Value<DateTime?> resolvedAt = const Value.absent(),
  }) => SaleEventRow(
    id: id ?? this.id,
    marketplace: marketplace ?? this.marketplace,
    externalOrderId: externalOrderId.present
        ? externalOrderId.value
        : this.externalOrderId,
    inventoryItemId: inventoryItemId.present
        ? inventoryItemId.value
        : this.inventoryItemId,
    cardName: cardName ?? this.cardName,
    quantity: quantity ?? this.quantity,
    unitPrice: unitPrice.present ? unitPrice.value : this.unitPrice,
    soldAt: soldAt ?? this.soldAt,
    resolved: resolved ?? this.resolved,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
  );
  SaleEventRow copyWithCompanion(SaleEventsCompanion data) {
    return SaleEventRow(
      id: data.id.present ? data.id.value : this.id,
      marketplace: data.marketplace.present
          ? data.marketplace.value
          : this.marketplace,
      externalOrderId: data.externalOrderId.present
          ? data.externalOrderId.value
          : this.externalOrderId,
      inventoryItemId: data.inventoryItemId.present
          ? data.inventoryItemId.value
          : this.inventoryItemId,
      cardName: data.cardName.present ? data.cardName.value : this.cardName,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      soldAt: data.soldAt.present ? data.soldAt.value : this.soldAt,
      resolved: data.resolved.present ? data.resolved.value : this.resolved,
      resolvedAt: data.resolvedAt.present
          ? data.resolvedAt.value
          : this.resolvedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleEventRow(')
          ..write('id: $id, ')
          ..write('marketplace: $marketplace, ')
          ..write('externalOrderId: $externalOrderId, ')
          ..write('inventoryItemId: $inventoryItemId, ')
          ..write('cardName: $cardName, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('soldAt: $soldAt, ')
          ..write('resolved: $resolved, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    marketplace,
    externalOrderId,
    inventoryItemId,
    cardName,
    quantity,
    unitPrice,
    soldAt,
    resolved,
    resolvedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleEventRow &&
          other.id == this.id &&
          other.marketplace == this.marketplace &&
          other.externalOrderId == this.externalOrderId &&
          other.inventoryItemId == this.inventoryItemId &&
          other.cardName == this.cardName &&
          other.quantity == this.quantity &&
          other.unitPrice == this.unitPrice &&
          other.soldAt == this.soldAt &&
          other.resolved == this.resolved &&
          other.resolvedAt == this.resolvedAt);
}

class SaleEventsCompanion extends UpdateCompanion<SaleEventRow> {
  final Value<int> id;
  final Value<Marketplace> marketplace;
  final Value<String?> externalOrderId;
  final Value<int?> inventoryItemId;
  final Value<String> cardName;
  final Value<int> quantity;
  final Value<Money?> unitPrice;
  final Value<DateTime> soldAt;
  final Value<bool> resolved;
  final Value<DateTime?> resolvedAt;
  const SaleEventsCompanion({
    this.id = const Value.absent(),
    this.marketplace = const Value.absent(),
    this.externalOrderId = const Value.absent(),
    this.inventoryItemId = const Value.absent(),
    this.cardName = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.soldAt = const Value.absent(),
    this.resolved = const Value.absent(),
    this.resolvedAt = const Value.absent(),
  });
  SaleEventsCompanion.insert({
    this.id = const Value.absent(),
    required Marketplace marketplace,
    this.externalOrderId = const Value.absent(),
    this.inventoryItemId = const Value.absent(),
    required String cardName,
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    required DateTime soldAt,
    this.resolved = const Value.absent(),
    this.resolvedAt = const Value.absent(),
  }) : marketplace = Value(marketplace),
       cardName = Value(cardName),
       soldAt = Value(soldAt);
  static Insertable<SaleEventRow> custom({
    Expression<int>? id,
    Expression<String>? marketplace,
    Expression<String>? externalOrderId,
    Expression<int>? inventoryItemId,
    Expression<String>? cardName,
    Expression<int>? quantity,
    Expression<int>? unitPrice,
    Expression<DateTime>? soldAt,
    Expression<bool>? resolved,
    Expression<DateTime>? resolvedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (marketplace != null) 'marketplace': marketplace,
      if (externalOrderId != null) 'external_order_id': externalOrderId,
      if (inventoryItemId != null) 'inventory_item_id': inventoryItemId,
      if (cardName != null) 'card_name': cardName,
      if (quantity != null) 'quantity': quantity,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (soldAt != null) 'sold_at': soldAt,
      if (resolved != null) 'resolved': resolved,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
    });
  }

  SaleEventsCompanion copyWith({
    Value<int>? id,
    Value<Marketplace>? marketplace,
    Value<String?>? externalOrderId,
    Value<int?>? inventoryItemId,
    Value<String>? cardName,
    Value<int>? quantity,
    Value<Money?>? unitPrice,
    Value<DateTime>? soldAt,
    Value<bool>? resolved,
    Value<DateTime?>? resolvedAt,
  }) {
    return SaleEventsCompanion(
      id: id ?? this.id,
      marketplace: marketplace ?? this.marketplace,
      externalOrderId: externalOrderId ?? this.externalOrderId,
      inventoryItemId: inventoryItemId ?? this.inventoryItemId,
      cardName: cardName ?? this.cardName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      soldAt: soldAt ?? this.soldAt,
      resolved: resolved ?? this.resolved,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (marketplace.present) {
      map['marketplace'] = Variable<String>(
        $SaleEventsTable.$convertermarketplace.toSql(marketplace.value),
      );
    }
    if (externalOrderId.present) {
      map['external_order_id'] = Variable<String>(externalOrderId.value);
    }
    if (inventoryItemId.present) {
      map['inventory_item_id'] = Variable<int>(inventoryItemId.value);
    }
    if (cardName.present) {
      map['card_name'] = Variable<String>(cardName.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<int>(
        $SaleEventsTable.$converterunitPricen.toSql(unitPrice.value),
      );
    }
    if (soldAt.present) {
      map['sold_at'] = Variable<DateTime>(soldAt.value);
    }
    if (resolved.present) {
      map['resolved'] = Variable<bool>(resolved.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleEventsCompanion(')
          ..write('id: $id, ')
          ..write('marketplace: $marketplace, ')
          ..write('externalOrderId: $externalOrderId, ')
          ..write('inventoryItemId: $inventoryItemId, ')
          ..write('cardName: $cardName, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('soldAt: $soldAt, ')
          ..write('resolved: $resolved, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }
}

class $CardTraderBlueprintsTable extends CardTraderBlueprints
    with TableInfo<$CardTraderBlueprintsTable, CardTraderBlueprintRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardTraderBlueprintsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scryfallIdMeta = const VerificationMeta(
    'scryfallId',
  );
  @override
  late final GeneratedColumn<String> scryfallId = GeneratedColumn<String>(
    'scryfall_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blueprintIdMeta = const VerificationMeta(
    'blueprintId',
  );
  @override
  late final GeneratedColumn<int> blueprintId = GeneratedColumn<int>(
    'blueprint_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expansionIdMeta = const VerificationMeta(
    'expansionId',
  );
  @override
  late final GeneratedColumn<int> expansionId = GeneratedColumn<int>(
    'expansion_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    scryfallId,
    blueprintId,
    expansionId,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_trader_blueprints';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardTraderBlueprintRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scryfall_id')) {
      context.handle(
        _scryfallIdMeta,
        scryfallId.isAcceptableOrUnknown(data['scryfall_id']!, _scryfallIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scryfallIdMeta);
    }
    if (data.containsKey('blueprint_id')) {
      context.handle(
        _blueprintIdMeta,
        blueprintId.isAcceptableOrUnknown(
          data['blueprint_id']!,
          _blueprintIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_blueprintIdMeta);
    }
    if (data.containsKey('expansion_id')) {
      context.handle(
        _expansionIdMeta,
        expansionId.isAcceptableOrUnknown(
          data['expansion_id']!,
          _expansionIdMeta,
        ),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scryfallId};
  @override
  CardTraderBlueprintRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardTraderBlueprintRow(
      scryfallId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scryfall_id'],
      )!,
      blueprintId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}blueprint_id'],
      )!,
      expansionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expansion_id'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CardTraderBlueprintsTable createAlias(String alias) {
    return $CardTraderBlueprintsTable(attachedDatabase, alias);
  }
}

class CardTraderBlueprintRow extends DataClass
    implements Insertable<CardTraderBlueprintRow> {
  final String scryfallId;
  final int blueprintId;
  final int? expansionId;
  final DateTime fetchedAt;
  const CardTraderBlueprintRow({
    required this.scryfallId,
    required this.blueprintId,
    this.expansionId,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scryfall_id'] = Variable<String>(scryfallId);
    map['blueprint_id'] = Variable<int>(blueprintId);
    if (!nullToAbsent || expansionId != null) {
      map['expansion_id'] = Variable<int>(expansionId);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CardTraderBlueprintsCompanion toCompanion(bool nullToAbsent) {
    return CardTraderBlueprintsCompanion(
      scryfallId: Value(scryfallId),
      blueprintId: Value(blueprintId),
      expansionId: expansionId == null && nullToAbsent
          ? const Value.absent()
          : Value(expansionId),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CardTraderBlueprintRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardTraderBlueprintRow(
      scryfallId: serializer.fromJson<String>(json['scryfallId']),
      blueprintId: serializer.fromJson<int>(json['blueprintId']),
      expansionId: serializer.fromJson<int?>(json['expansionId']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scryfallId': serializer.toJson<String>(scryfallId),
      'blueprintId': serializer.toJson<int>(blueprintId),
      'expansionId': serializer.toJson<int?>(expansionId),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CardTraderBlueprintRow copyWith({
    String? scryfallId,
    int? blueprintId,
    Value<int?> expansionId = const Value.absent(),
    DateTime? fetchedAt,
  }) => CardTraderBlueprintRow(
    scryfallId: scryfallId ?? this.scryfallId,
    blueprintId: blueprintId ?? this.blueprintId,
    expansionId: expansionId.present ? expansionId.value : this.expansionId,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CardTraderBlueprintRow copyWithCompanion(CardTraderBlueprintsCompanion data) {
    return CardTraderBlueprintRow(
      scryfallId: data.scryfallId.present
          ? data.scryfallId.value
          : this.scryfallId,
      blueprintId: data.blueprintId.present
          ? data.blueprintId.value
          : this.blueprintId,
      expansionId: data.expansionId.present
          ? data.expansionId.value
          : this.expansionId,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardTraderBlueprintRow(')
          ..write('scryfallId: $scryfallId, ')
          ..write('blueprintId: $blueprintId, ')
          ..write('expansionId: $expansionId, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(scryfallId, blueprintId, expansionId, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardTraderBlueprintRow &&
          other.scryfallId == this.scryfallId &&
          other.blueprintId == this.blueprintId &&
          other.expansionId == this.expansionId &&
          other.fetchedAt == this.fetchedAt);
}

class CardTraderBlueprintsCompanion
    extends UpdateCompanion<CardTraderBlueprintRow> {
  final Value<String> scryfallId;
  final Value<int> blueprintId;
  final Value<int?> expansionId;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CardTraderBlueprintsCompanion({
    this.scryfallId = const Value.absent(),
    this.blueprintId = const Value.absent(),
    this.expansionId = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardTraderBlueprintsCompanion.insert({
    required String scryfallId,
    required int blueprintId,
    this.expansionId = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : scryfallId = Value(scryfallId),
       blueprintId = Value(blueprintId),
       fetchedAt = Value(fetchedAt);
  static Insertable<CardTraderBlueprintRow> custom({
    Expression<String>? scryfallId,
    Expression<int>? blueprintId,
    Expression<int>? expansionId,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scryfallId != null) 'scryfall_id': scryfallId,
      if (blueprintId != null) 'blueprint_id': blueprintId,
      if (expansionId != null) 'expansion_id': expansionId,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardTraderBlueprintsCompanion copyWith({
    Value<String>? scryfallId,
    Value<int>? blueprintId,
    Value<int?>? expansionId,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CardTraderBlueprintsCompanion(
      scryfallId: scryfallId ?? this.scryfallId,
      blueprintId: blueprintId ?? this.blueprintId,
      expansionId: expansionId ?? this.expansionId,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scryfallId.present) {
      map['scryfall_id'] = Variable<String>(scryfallId.value);
    }
    if (blueprintId.present) {
      map['blueprint_id'] = Variable<int>(blueprintId.value);
    }
    if (expansionId.present) {
      map['expansion_id'] = Variable<int>(expansionId.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardTraderBlueprintsCompanion(')
          ..write('scryfallId: $scryfallId, ')
          ..write('blueprintId: $blueprintId, ')
          ..write('expansionId: $expansionId, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiDeckIdeasTable extends AiDeckIdeas
    with TableInfo<$AiDeckIdeasTable, AiDeckIdeaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiDeckIdeasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _requestJsonMeta = const VerificationMeta(
    'requestJson',
  );
  @override
  late final GeneratedColumn<String> requestJson = GeneratedColumn<String>(
    'request_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ideaJsonMeta = const VerificationMeta(
    'ideaJson',
  );
  @override
  late final GeneratedColumn<String> ideaJson = GeneratedColumn<String>(
    'idea_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    requestJson,
    ideaJson,
    modelId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_deck_ideas';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiDeckIdeaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('request_json')) {
      context.handle(
        _requestJsonMeta,
        requestJson.isAcceptableOrUnknown(
          data['request_json']!,
          _requestJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestJsonMeta);
    }
    if (data.containsKey('idea_json')) {
      context.handle(
        _ideaJsonMeta,
        ideaJson.isAcceptableOrUnknown(data['idea_json']!, _ideaJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_ideaJsonMeta);
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiDeckIdeaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiDeckIdeaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      requestJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}request_json'],
      )!,
      ideaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idea_json'],
      )!,
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AiDeckIdeasTable createAlias(String alias) {
    return $AiDeckIdeasTable(attachedDatabase, alias);
  }
}

class AiDeckIdeaRow extends DataClass implements Insertable<AiDeckIdeaRow> {
  final int id;

  /// `DeckIdeaRequest.toJson()`.
  final String requestJson;

  /// `DeckIdea.toJson()`.
  final String ideaJson;
  final String? modelId;
  final DateTime createdAt;
  const AiDeckIdeaRow({
    required this.id,
    required this.requestJson,
    required this.ideaJson,
    this.modelId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['request_json'] = Variable<String>(requestJson);
    map['idea_json'] = Variable<String>(ideaJson);
    if (!nullToAbsent || modelId != null) {
      map['model_id'] = Variable<String>(modelId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AiDeckIdeasCompanion toCompanion(bool nullToAbsent) {
    return AiDeckIdeasCompanion(
      id: Value(id),
      requestJson: Value(requestJson),
      ideaJson: Value(ideaJson),
      modelId: modelId == null && nullToAbsent
          ? const Value.absent()
          : Value(modelId),
      createdAt: Value(createdAt),
    );
  }

  factory AiDeckIdeaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiDeckIdeaRow(
      id: serializer.fromJson<int>(json['id']),
      requestJson: serializer.fromJson<String>(json['requestJson']),
      ideaJson: serializer.fromJson<String>(json['ideaJson']),
      modelId: serializer.fromJson<String?>(json['modelId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'requestJson': serializer.toJson<String>(requestJson),
      'ideaJson': serializer.toJson<String>(ideaJson),
      'modelId': serializer.toJson<String?>(modelId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AiDeckIdeaRow copyWith({
    int? id,
    String? requestJson,
    String? ideaJson,
    Value<String?> modelId = const Value.absent(),
    DateTime? createdAt,
  }) => AiDeckIdeaRow(
    id: id ?? this.id,
    requestJson: requestJson ?? this.requestJson,
    ideaJson: ideaJson ?? this.ideaJson,
    modelId: modelId.present ? modelId.value : this.modelId,
    createdAt: createdAt ?? this.createdAt,
  );
  AiDeckIdeaRow copyWithCompanion(AiDeckIdeasCompanion data) {
    return AiDeckIdeaRow(
      id: data.id.present ? data.id.value : this.id,
      requestJson: data.requestJson.present
          ? data.requestJson.value
          : this.requestJson,
      ideaJson: data.ideaJson.present ? data.ideaJson.value : this.ideaJson,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiDeckIdeaRow(')
          ..write('id: $id, ')
          ..write('requestJson: $requestJson, ')
          ..write('ideaJson: $ideaJson, ')
          ..write('modelId: $modelId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, requestJson, ideaJson, modelId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiDeckIdeaRow &&
          other.id == this.id &&
          other.requestJson == this.requestJson &&
          other.ideaJson == this.ideaJson &&
          other.modelId == this.modelId &&
          other.createdAt == this.createdAt);
}

class AiDeckIdeasCompanion extends UpdateCompanion<AiDeckIdeaRow> {
  final Value<int> id;
  final Value<String> requestJson;
  final Value<String> ideaJson;
  final Value<String?> modelId;
  final Value<DateTime> createdAt;
  const AiDeckIdeasCompanion({
    this.id = const Value.absent(),
    this.requestJson = const Value.absent(),
    this.ideaJson = const Value.absent(),
    this.modelId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AiDeckIdeasCompanion.insert({
    this.id = const Value.absent(),
    required String requestJson,
    required String ideaJson,
    this.modelId = const Value.absent(),
    required DateTime createdAt,
  }) : requestJson = Value(requestJson),
       ideaJson = Value(ideaJson),
       createdAt = Value(createdAt);
  static Insertable<AiDeckIdeaRow> custom({
    Expression<int>? id,
    Expression<String>? requestJson,
    Expression<String>? ideaJson,
    Expression<String>? modelId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (requestJson != null) 'request_json': requestJson,
      if (ideaJson != null) 'idea_json': ideaJson,
      if (modelId != null) 'model_id': modelId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AiDeckIdeasCompanion copyWith({
    Value<int>? id,
    Value<String>? requestJson,
    Value<String>? ideaJson,
    Value<String?>? modelId,
    Value<DateTime>? createdAt,
  }) {
    return AiDeckIdeasCompanion(
      id: id ?? this.id,
      requestJson: requestJson ?? this.requestJson,
      ideaJson: ideaJson ?? this.ideaJson,
      modelId: modelId ?? this.modelId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (requestJson.present) {
      map['request_json'] = Variable<String>(requestJson.value);
    }
    if (ideaJson.present) {
      map['idea_json'] = Variable<String>(ideaJson.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiDeckIdeasCompanion(')
          ..write('id: $id, ')
          ..write('requestJson: $requestJson, ')
          ..write('ideaJson: $ideaJson, ')
          ..write('modelId: $modelId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TodoDismissalsTable extends TodoDismissals
    with TableInfo<$TodoDismissalsTable, TodoDismissalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodoDismissalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _todoIdMeta = const VerificationMeta('todoId');
  @override
  late final GeneratedColumn<String> todoId = GeneratedColumn<String>(
    'todo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dismissedAtMeta = const VerificationMeta(
    'dismissedAt',
  );
  @override
  late final GeneratedColumn<DateTime> dismissedAt = GeneratedColumn<DateTime>(
    'dismissed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [todoId, dismissedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'todo_dismissals';
  @override
  VerificationContext validateIntegrity(
    Insertable<TodoDismissalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('todo_id')) {
      context.handle(
        _todoIdMeta,
        todoId.isAcceptableOrUnknown(data['todo_id']!, _todoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_todoIdMeta);
    }
    if (data.containsKey('dismissed_at')) {
      context.handle(
        _dismissedAtMeta,
        dismissedAt.isAcceptableOrUnknown(
          data['dismissed_at']!,
          _dismissedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dismissedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {todoId};
  @override
  TodoDismissalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TodoDismissalRow(
      todoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}todo_id'],
      )!,
      dismissedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dismissed_at'],
      )!,
    );
  }

  @override
  $TodoDismissalsTable createAlias(String alias) {
    return $TodoDismissalsTable(attachedDatabase, alias);
  }
}

class TodoDismissalRow extends DataClass
    implements Insertable<TodoDismissalRow> {
  final String todoId;
  final DateTime dismissedAt;
  const TodoDismissalRow({required this.todoId, required this.dismissedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['todo_id'] = Variable<String>(todoId);
    map['dismissed_at'] = Variable<DateTime>(dismissedAt);
    return map;
  }

  TodoDismissalsCompanion toCompanion(bool nullToAbsent) {
    return TodoDismissalsCompanion(
      todoId: Value(todoId),
      dismissedAt: Value(dismissedAt),
    );
  }

  factory TodoDismissalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TodoDismissalRow(
      todoId: serializer.fromJson<String>(json['todoId']),
      dismissedAt: serializer.fromJson<DateTime>(json['dismissedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'todoId': serializer.toJson<String>(todoId),
      'dismissedAt': serializer.toJson<DateTime>(dismissedAt),
    };
  }

  TodoDismissalRow copyWith({String? todoId, DateTime? dismissedAt}) =>
      TodoDismissalRow(
        todoId: todoId ?? this.todoId,
        dismissedAt: dismissedAt ?? this.dismissedAt,
      );
  TodoDismissalRow copyWithCompanion(TodoDismissalsCompanion data) {
    return TodoDismissalRow(
      todoId: data.todoId.present ? data.todoId.value : this.todoId,
      dismissedAt: data.dismissedAt.present
          ? data.dismissedAt.value
          : this.dismissedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TodoDismissalRow(')
          ..write('todoId: $todoId, ')
          ..write('dismissedAt: $dismissedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(todoId, dismissedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TodoDismissalRow &&
          other.todoId == this.todoId &&
          other.dismissedAt == this.dismissedAt);
}

class TodoDismissalsCompanion extends UpdateCompanion<TodoDismissalRow> {
  final Value<String> todoId;
  final Value<DateTime> dismissedAt;
  final Value<int> rowid;
  const TodoDismissalsCompanion({
    this.todoId = const Value.absent(),
    this.dismissedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TodoDismissalsCompanion.insert({
    required String todoId,
    required DateTime dismissedAt,
    this.rowid = const Value.absent(),
  }) : todoId = Value(todoId),
       dismissedAt = Value(dismissedAt);
  static Insertable<TodoDismissalRow> custom({
    Expression<String>? todoId,
    Expression<DateTime>? dismissedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (todoId != null) 'todo_id': todoId,
      if (dismissedAt != null) 'dismissed_at': dismissedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TodoDismissalsCompanion copyWith({
    Value<String>? todoId,
    Value<DateTime>? dismissedAt,
    Value<int>? rowid,
  }) {
    return TodoDismissalsCompanion(
      todoId: todoId ?? this.todoId,
      dismissedAt: dismissedAt ?? this.dismissedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (todoId.present) {
      map['todo_id'] = Variable<String>(todoId.value);
    }
    if (dismissedAt.present) {
      map['dismissed_at'] = Variable<DateTime>(dismissedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodoDismissalsCompanion(')
          ..write('todoId: $todoId, ')
          ..write('dismissedAt: $dismissedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  const AppSettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingRow copyWith({String? key, String? value}) =>
      AppSettingRow(key: key ?? this.key, value: value ?? this.value);
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedCardsTable cachedCards = $CachedCardsTable(this);
  late final $CardNamesTable cardNames = $CardNamesTable(this);
  late final $CardSetsTable cardSets = $CardSetsTable(this);
  late final $StorageLocationsTable storageLocations = $StorageLocationsTable(
    this,
  );
  late final $DecksTable decks = $DecksTable(this);
  late final $InventoryItemsTable inventoryItems = $InventoryItemsTable(this);
  late final $DeckEntriesTable deckEntries = $DeckEntriesTable(this);
  late final $PriceQuotesTable priceQuotes = $PriceQuotesTable(this);
  late final $CardmarketPriceGuideTable cardmarketPriceGuide =
      $CardmarketPriceGuideTable(this);
  late final $MarketplaceFeesTable marketplaceFees = $MarketplaceFeesTable(
    this,
  );
  late final $ListingsTable listings = $ListingsTable(this);
  late final $SaleEventsTable saleEvents = $SaleEventsTable(this);
  late final $CardTraderBlueprintsTable cardTraderBlueprints =
      $CardTraderBlueprintsTable(this);
  late final $AiDeckIdeasTable aiDeckIdeas = $AiDeckIdeasTable(this);
  late final $TodoDismissalsTable todoDismissals = $TodoDismissalsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final Index idxCachedCardsName = Index(
    'idx_cached_cards_name',
    'CREATE INDEX idx_cached_cards_name ON cached_cards (oracle_name)',
  );
  late final Index idxCachedCardsSetNumber = Index(
    'idx_cached_cards_set_number',
    'CREATE INDEX idx_cached_cards_set_number ON cached_cards (set_code, collector_number, lang)',
  );
  late final Index idxCardNamesNormalized = Index(
    'idx_card_names_normalized',
    'CREATE INDEX idx_card_names_normalized ON card_names (normalized)',
  );
  late final Index idxCardNamesOracle = Index(
    'idx_card_names_oracle',
    'CREATE INDEX idx_card_names_oracle ON card_names (oracle_name)',
  );
  late final Index idxInventoryStatus = Index(
    'idx_inventory_status',
    'CREATE INDEX idx_inventory_status ON inventory_items (status)',
  );
  late final Index idxInventoryCardName = Index(
    'idx_inventory_card_name',
    'CREATE INDEX idx_inventory_card_name ON inventory_items (card_name)',
  );
  late final Index idxInventoryScryfall = Index(
    'idx_inventory_scryfall',
    'CREATE INDEX idx_inventory_scryfall ON inventory_items (scryfall_id)',
  );
  late final Index idxInventoryLocation = Index(
    'idx_inventory_location',
    'CREATE INDEX idx_inventory_location ON inventory_items (location_id)',
  );
  late final Index idxInventoryDeck = Index(
    'idx_inventory_deck',
    'CREATE INDEX idx_inventory_deck ON inventory_items (deck_id)',
  );
  late final Index idxDeckEntriesDeck = Index(
    'idx_deck_entries_deck',
    'CREATE INDEX idx_deck_entries_deck ON deck_entries (deck_id)',
  );
  late final Index idxListingsItem = Index(
    'idx_listings_item',
    'CREATE INDEX idx_listings_item ON listings (inventory_item_id)',
  );
  late final Index idxListingsExternal = Index(
    'idx_listings_external',
    'CREATE INDEX idx_listings_external ON listings (marketplace, external_id)',
  );
  late final Index idxSaleEventsOrder = Index(
    'idx_sale_events_order',
    'CREATE INDEX idx_sale_events_order ON sale_events (marketplace, external_order_id)',
  );
  late final Index idxSaleEventsResolved = Index(
    'idx_sale_events_resolved',
    'CREATE INDEX idx_sale_events_resolved ON sale_events (resolved)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedCards,
    cardNames,
    cardSets,
    storageLocations,
    decks,
    inventoryItems,
    deckEntries,
    priceQuotes,
    cardmarketPriceGuide,
    marketplaceFees,
    listings,
    saleEvents,
    cardTraderBlueprints,
    aiDeckIdeas,
    todoDismissals,
    appSettings,
    idxCachedCardsName,
    idxCachedCardsSetNumber,
    idxCardNamesNormalized,
    idxCardNamesOracle,
    idxInventoryStatus,
    idxInventoryCardName,
    idxInventoryScryfall,
    idxInventoryLocation,
    idxInventoryDeck,
    idxDeckEntriesDeck,
    idxListingsItem,
    idxListingsExternal,
    idxSaleEventsOrder,
    idxSaleEventsResolved,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'storage_locations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inventory_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inventory_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deck_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'inventory_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('listings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'inventory_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sale_events', kind: UpdateKind.update)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$CachedCardsTableCreateCompanionBuilder =
    CachedCardsCompanion Function({
      required String scryfallId,
      Value<String?> oracleId,
      required String oracleName,
      Value<String?> printedName,
      required String setCode,
      required String setName,
      required String collectorNumber,
      required CardLanguage lang,
      required Rarity rarity,
      Value<List<MtgColor>> colors,
      Value<List<MtgColor>> colorIdentity,
      Value<String?> typeLine,
      Value<String?> manaCost,
      Value<double> cmc,
      Value<int?> cardmarketId,
      Value<bool> gameChanger,
      Value<String?> imageSmall,
      Value<String?> imageNormal,
      Value<String?> imageArtCrop,
      Value<Money?> priceEur,
      Value<Money?> priceEurFoil,
      Value<bool> hasNonFoil,
      Value<bool> hasFoil,
      Value<Map<String, String>> legalities,
      Value<DateTime?> releasedAt,
      Value<String?> rawJson,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CachedCardsTableUpdateCompanionBuilder =
    CachedCardsCompanion Function({
      Value<String> scryfallId,
      Value<String?> oracleId,
      Value<String> oracleName,
      Value<String?> printedName,
      Value<String> setCode,
      Value<String> setName,
      Value<String> collectorNumber,
      Value<CardLanguage> lang,
      Value<Rarity> rarity,
      Value<List<MtgColor>> colors,
      Value<List<MtgColor>> colorIdentity,
      Value<String?> typeLine,
      Value<String?> manaCost,
      Value<double> cmc,
      Value<int?> cardmarketId,
      Value<bool> gameChanger,
      Value<String?> imageSmall,
      Value<String?> imageNormal,
      Value<String?> imageArtCrop,
      Value<Money?> priceEur,
      Value<Money?> priceEurFoil,
      Value<bool> hasNonFoil,
      Value<bool> hasFoil,
      Value<Map<String, String>> legalities,
      Value<DateTime?> releasedAt,
      Value<String?> rawJson,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CachedCardsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedCardsTable> {
  $$CachedCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oracleId => $composableBuilder(
    column: $table.oracleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oracleName => $composableBuilder(
    column: $table.oracleName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get printedName => $composableBuilder(
    column: $table.printedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setCode => $composableBuilder(
    column: $table.setCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setName => $composableBuilder(
    column: $table.setName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CardLanguage, CardLanguage, String> get lang =>
      $composableBuilder(
        column: $table.lang,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Rarity, Rarity, String> get rarity =>
      $composableBuilder(
        column: $table.rarity,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<MtgColor>, List<MtgColor>, String>
  get colors => $composableBuilder(
    column: $table.colors,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<MtgColor>, List<MtgColor>, String>
  get colorIdentity => $composableBuilder(
    column: $table.colorIdentity,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manaCost => $composableBuilder(
    column: $table.manaCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cmc => $composableBuilder(
    column: $table.cmc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cardmarketId => $composableBuilder(
    column: $table.cardmarketId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gameChanger => $composableBuilder(
    column: $table.gameChanger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageSmall => $composableBuilder(
    column: $table.imageSmall,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageNormal => $composableBuilder(
    column: $table.imageNormal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageArtCrop => $composableBuilder(
    column: $table.imageArtCrop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Money?, Money, int> get priceEur =>
      $composableBuilder(
        column: $table.priceEur,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get priceEurFoil =>
      $composableBuilder(
        column: $table.priceEurFoil,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get hasNonFoil => $composableBuilder(
    column: $table.hasNonFoil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasFoil => $composableBuilder(
    column: $table.hasFoil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, String>,
    Map<String, String>,
    String
  >
  get legalities => $composableBuilder(
    column: $table.legalities,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawJson => $composableBuilder(
    column: $table.rawJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedCardsTable> {
  $$CachedCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oracleId => $composableBuilder(
    column: $table.oracleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oracleName => $composableBuilder(
    column: $table.oracleName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get printedName => $composableBuilder(
    column: $table.printedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setCode => $composableBuilder(
    column: $table.setCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setName => $composableBuilder(
    column: $table.setName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colors => $composableBuilder(
    column: $table.colors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorIdentity => $composableBuilder(
    column: $table.colorIdentity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manaCost => $composableBuilder(
    column: $table.manaCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cmc => $composableBuilder(
    column: $table.cmc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cardmarketId => $composableBuilder(
    column: $table.cardmarketId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gameChanger => $composableBuilder(
    column: $table.gameChanger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageSmall => $composableBuilder(
    column: $table.imageSmall,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageNormal => $composableBuilder(
    column: $table.imageNormal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageArtCrop => $composableBuilder(
    column: $table.imageArtCrop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceEur => $composableBuilder(
    column: $table.priceEur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceEurFoil => $composableBuilder(
    column: $table.priceEurFoil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasNonFoil => $composableBuilder(
    column: $table.hasNonFoil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasFoil => $composableBuilder(
    column: $table.hasFoil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get legalities => $composableBuilder(
    column: $table.legalities,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawJson => $composableBuilder(
    column: $table.rawJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedCardsTable> {
  $$CachedCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get oracleId =>
      $composableBuilder(column: $table.oracleId, builder: (column) => column);

  GeneratedColumn<String> get oracleName => $composableBuilder(
    column: $table.oracleName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get printedName => $composableBuilder(
    column: $table.printedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get setCode =>
      $composableBuilder(column: $table.setCode, builder: (column) => column);

  GeneratedColumn<String> get setName =>
      $composableBuilder(column: $table.setName, builder: (column) => column);

  GeneratedColumn<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<CardLanguage, String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Rarity, String> get rarity =>
      $composableBuilder(column: $table.rarity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<MtgColor>, String> get colors =>
      $composableBuilder(column: $table.colors, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<MtgColor>, String> get colorIdentity =>
      $composableBuilder(
        column: $table.colorIdentity,
        builder: (column) => column,
      );

  GeneratedColumn<String> get typeLine =>
      $composableBuilder(column: $table.typeLine, builder: (column) => column);

  GeneratedColumn<String> get manaCost =>
      $composableBuilder(column: $table.manaCost, builder: (column) => column);

  GeneratedColumn<double> get cmc =>
      $composableBuilder(column: $table.cmc, builder: (column) => column);

  GeneratedColumn<int> get cardmarketId => $composableBuilder(
    column: $table.cardmarketId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get gameChanger => $composableBuilder(
    column: $table.gameChanger,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageSmall => $composableBuilder(
    column: $table.imageSmall,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageNormal => $composableBuilder(
    column: $table.imageNormal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageArtCrop => $composableBuilder(
    column: $table.imageArtCrop,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Money?, int> get priceEur =>
      $composableBuilder(column: $table.priceEur, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get priceEurFoil =>
      $composableBuilder(
        column: $table.priceEurFoil,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get hasNonFoil => $composableBuilder(
    column: $table.hasNonFoil,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasFoil =>
      $composableBuilder(column: $table.hasFoil, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, String>, String>
  get legalities => $composableBuilder(
    column: $table.legalities,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawJson =>
      $composableBuilder(column: $table.rawJson, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedCardsTable,
          CachedCardRow,
          $$CachedCardsTableFilterComposer,
          $$CachedCardsTableOrderingComposer,
          $$CachedCardsTableAnnotationComposer,
          $$CachedCardsTableCreateCompanionBuilder,
          $$CachedCardsTableUpdateCompanionBuilder,
          (
            CachedCardRow,
            BaseReferences<_$AppDatabase, $CachedCardsTable, CachedCardRow>,
          ),
          CachedCardRow,
          PrefetchHooks Function()
        > {
  $$CachedCardsTableTableManager(_$AppDatabase db, $CachedCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scryfallId = const Value.absent(),
                Value<String?> oracleId = const Value.absent(),
                Value<String> oracleName = const Value.absent(),
                Value<String?> printedName = const Value.absent(),
                Value<String> setCode = const Value.absent(),
                Value<String> setName = const Value.absent(),
                Value<String> collectorNumber = const Value.absent(),
                Value<CardLanguage> lang = const Value.absent(),
                Value<Rarity> rarity = const Value.absent(),
                Value<List<MtgColor>> colors = const Value.absent(),
                Value<List<MtgColor>> colorIdentity = const Value.absent(),
                Value<String?> typeLine = const Value.absent(),
                Value<String?> manaCost = const Value.absent(),
                Value<double> cmc = const Value.absent(),
                Value<int?> cardmarketId = const Value.absent(),
                Value<bool> gameChanger = const Value.absent(),
                Value<String?> imageSmall = const Value.absent(),
                Value<String?> imageNormal = const Value.absent(),
                Value<String?> imageArtCrop = const Value.absent(),
                Value<Money?> priceEur = const Value.absent(),
                Value<Money?> priceEurFoil = const Value.absent(),
                Value<bool> hasNonFoil = const Value.absent(),
                Value<bool> hasFoil = const Value.absent(),
                Value<Map<String, String>> legalities = const Value.absent(),
                Value<DateTime?> releasedAt = const Value.absent(),
                Value<String?> rawJson = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedCardsCompanion(
                scryfallId: scryfallId,
                oracleId: oracleId,
                oracleName: oracleName,
                printedName: printedName,
                setCode: setCode,
                setName: setName,
                collectorNumber: collectorNumber,
                lang: lang,
                rarity: rarity,
                colors: colors,
                colorIdentity: colorIdentity,
                typeLine: typeLine,
                manaCost: manaCost,
                cmc: cmc,
                cardmarketId: cardmarketId,
                gameChanger: gameChanger,
                imageSmall: imageSmall,
                imageNormal: imageNormal,
                imageArtCrop: imageArtCrop,
                priceEur: priceEur,
                priceEurFoil: priceEurFoil,
                hasNonFoil: hasNonFoil,
                hasFoil: hasFoil,
                legalities: legalities,
                releasedAt: releasedAt,
                rawJson: rawJson,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scryfallId,
                Value<String?> oracleId = const Value.absent(),
                required String oracleName,
                Value<String?> printedName = const Value.absent(),
                required String setCode,
                required String setName,
                required String collectorNumber,
                required CardLanguage lang,
                required Rarity rarity,
                Value<List<MtgColor>> colors = const Value.absent(),
                Value<List<MtgColor>> colorIdentity = const Value.absent(),
                Value<String?> typeLine = const Value.absent(),
                Value<String?> manaCost = const Value.absent(),
                Value<double> cmc = const Value.absent(),
                Value<int?> cardmarketId = const Value.absent(),
                Value<bool> gameChanger = const Value.absent(),
                Value<String?> imageSmall = const Value.absent(),
                Value<String?> imageNormal = const Value.absent(),
                Value<String?> imageArtCrop = const Value.absent(),
                Value<Money?> priceEur = const Value.absent(),
                Value<Money?> priceEurFoil = const Value.absent(),
                Value<bool> hasNonFoil = const Value.absent(),
                Value<bool> hasFoil = const Value.absent(),
                Value<Map<String, String>> legalities = const Value.absent(),
                Value<DateTime?> releasedAt = const Value.absent(),
                Value<String?> rawJson = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedCardsCompanion.insert(
                scryfallId: scryfallId,
                oracleId: oracleId,
                oracleName: oracleName,
                printedName: printedName,
                setCode: setCode,
                setName: setName,
                collectorNumber: collectorNumber,
                lang: lang,
                rarity: rarity,
                colors: colors,
                colorIdentity: colorIdentity,
                typeLine: typeLine,
                manaCost: manaCost,
                cmc: cmc,
                cardmarketId: cardmarketId,
                gameChanger: gameChanger,
                imageSmall: imageSmall,
                imageNormal: imageNormal,
                imageArtCrop: imageArtCrop,
                priceEur: priceEur,
                priceEurFoil: priceEurFoil,
                hasNonFoil: hasNonFoil,
                hasFoil: hasFoil,
                legalities: legalities,
                releasedAt: releasedAt,
                rawJson: rawJson,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedCardsTable, CachedCardRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedCardsTable,
                    CachedCardRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedCardsTable,
      CachedCardRow,
      $$CachedCardsTableFilterComposer,
      $$CachedCardsTableOrderingComposer,
      $$CachedCardsTableAnnotationComposer,
      $$CachedCardsTableCreateCompanionBuilder,
      $$CachedCardsTableUpdateCompanionBuilder,
      (
        CachedCardRow,
        BaseReferences<_$AppDatabase, $CachedCardsTable, CachedCardRow>,
      ),
      CachedCardRow,
      PrefetchHooks Function()
    >;
typedef $$CardNamesTableCreateCompanionBuilder = CardNamesCompanion Function({
  required String name,
  required String normalized,
  Value<CardLanguage> lang,
  Value<String?> oracleName,
  Value<int> rowid,
});
typedef $$CardNamesTableUpdateCompanionBuilder = CardNamesCompanion Function({
  Value<String> name,
  Value<String> normalized,
  Value<CardLanguage> lang,
  Value<String?> oracleName,
  Value<int> rowid,
});

class $$CardNamesTableFilterComposer
    extends Composer<_$AppDatabase, $CardNamesTable> {
  $$CardNamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalized => $composableBuilder(
    column: $table.normalized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CardLanguage, CardLanguage, String> get lang =>
      $composableBuilder(
        column: $table.lang,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get oracleName => $composableBuilder(
    column: $table.oracleName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardNamesTableOrderingComposer
    extends Composer<_$AppDatabase, $CardNamesTable> {
  $$CardNamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalized => $composableBuilder(
    column: $table.normalized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oracleName => $composableBuilder(
    column: $table.oracleName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardNamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardNamesTable> {
  $$CardNamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get normalized => $composableBuilder(
    column: $table.normalized,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<CardLanguage, String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumn<String> get oracleName => $composableBuilder(
    column: $table.oracleName,
    builder: (column) => column,
  );
}

class $$CardNamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardNamesTable,
          CardNameRow,
          $$CardNamesTableFilterComposer,
          $$CardNamesTableOrderingComposer,
          $$CardNamesTableAnnotationComposer,
          $$CardNamesTableCreateCompanionBuilder,
          $$CardNamesTableUpdateCompanionBuilder,
          (
            CardNameRow,
            BaseReferences<_$AppDatabase, $CardNamesTable, CardNameRow>,
          ),
          CardNameRow,
          PrefetchHooks Function()
        > {
  $$CardNamesTableTableManager(_$AppDatabase db, $CardNamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardNamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardNamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardNamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<String> normalized = const Value.absent(),
                Value<CardLanguage> lang = const Value.absent(),
                Value<String?> oracleName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardNamesCompanion(
                name: name,
                normalized: normalized,
                lang: lang,
                oracleName: oracleName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                required String normalized,
                Value<CardLanguage> lang = const Value.absent(),
                Value<String?> oracleName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardNamesCompanion.insert(
                name: name,
                normalized: normalized,
                lang: lang,
                oracleName: oracleName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardNamesTable, CardNameRow>(table),
                  BaseReferences<_$AppDatabase, $CardNamesTable, CardNameRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardNamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardNamesTable,
      CardNameRow,
      $$CardNamesTableFilterComposer,
      $$CardNamesTableOrderingComposer,
      $$CardNamesTableAnnotationComposer,
      $$CardNamesTableCreateCompanionBuilder,
      $$CardNamesTableUpdateCompanionBuilder,
      (
        CardNameRow,
        BaseReferences<_$AppDatabase, $CardNamesTable, CardNameRow>,
      ),
      CardNameRow,
      PrefetchHooks Function()
    >;
typedef $$CardSetsTableCreateCompanionBuilder = CardSetsCompanion Function({
  required String code,
  required String name,
  Value<DateTime?> releasedAt,
  Value<String?> iconSvgUri,
  Value<int> cardCount,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$CardSetsTableUpdateCompanionBuilder = CardSetsCompanion Function({
  Value<String> code,
  Value<String> name,
  Value<DateTime?> releasedAt,
  Value<String?> iconSvgUri,
  Value<int> cardCount,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$CardSetsTableFilterComposer
    extends Composer<_$AppDatabase, $CardSetsTable> {
  $$CardSetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconSvgUri => $composableBuilder(
    column: $table.iconSvgUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cardCount => $composableBuilder(
    column: $table.cardCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardSetsTable> {
  $$CardSetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconSvgUri => $composableBuilder(
    column: $table.iconSvgUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cardCount => $composableBuilder(
    column: $table.cardCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardSetsTable> {
  $$CardSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconSvgUri => $composableBuilder(
    column: $table.iconSvgUri,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cardCount =>
      $composableBuilder(column: $table.cardCount, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CardSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardSetsTable,
          CardSetRow,
          $$CardSetsTableFilterComposer,
          $$CardSetsTableOrderingComposer,
          $$CardSetsTableAnnotationComposer,
          $$CardSetsTableCreateCompanionBuilder,
          $$CardSetsTableUpdateCompanionBuilder,
          (
            CardSetRow,
            BaseReferences<_$AppDatabase, $CardSetsTable, CardSetRow>,
          ),
          CardSetRow,
          PrefetchHooks Function()
        > {
  $$CardSetsTableTableManager(_$AppDatabase db, $CardSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime?> releasedAt = const Value.absent(),
                Value<String?> iconSvgUri = const Value.absent(),
                Value<int> cardCount = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardSetsCompanion(
                code: code,
                name: name,
                releasedAt: releasedAt,
                iconSvgUri: iconSvgUri,
                cardCount: cardCount,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required String name,
                Value<DateTime?> releasedAt = const Value.absent(),
                Value<String?> iconSvgUri = const Value.absent(),
                Value<int> cardCount = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CardSetsCompanion.insert(
                code: code,
                name: name,
                releasedAt: releasedAt,
                iconSvgUri: iconSvgUri,
                cardCount: cardCount,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardSetsTable, CardSetRow>(table),
                  BaseReferences<_$AppDatabase, $CardSetsTable, CardSetRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardSetsTable,
      CardSetRow,
      $$CardSetsTableFilterComposer,
      $$CardSetsTableOrderingComposer,
      $$CardSetsTableAnnotationComposer,
      $$CardSetsTableCreateCompanionBuilder,
      $$CardSetsTableUpdateCompanionBuilder,
      (CardSetRow, BaseReferences<_$AppDatabase, $CardSetsTable, CardSetRow>),
      CardSetRow,
      PrefetchHooks Function()
    >;
typedef $$StorageLocationsTableCreateCompanionBuilder =
    StorageLocationsCompanion Function({
      Value<int> id,
      required String name,
      required StorageLocationKind kind,
      Value<int> sortOrder,
      required DateTime createdAt,
    });
typedef $$StorageLocationsTableUpdateCompanionBuilder =
    StorageLocationsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<StorageLocationKind> kind,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
    });

final class $$StorageLocationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StorageLocationsTable,
          StorageLocationRow
        > {
  $$StorageLocationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$InventoryItemsTable, List<InventoryItemRow>>
  _inventoryItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.inventoryItems,
    aliasName: 'storage_locations__id__inventory_items__location_id',
  );

  $$InventoryItemsTableProcessedTableManager get inventoryItemsRefs {
    final manager = $$InventoryItemsTableTableManager(
      $_db,
      $_db.inventoryItems,
    ).filter((f) => f.locationId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_inventoryItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StorageLocationsTableFilterComposer
    extends Composer<_$AppDatabase, $StorageLocationsTable> {
  $$StorageLocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    StorageLocationKind,
    StorageLocationKind,
    String
  >
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> inventoryItemsRefs(
    Expression<bool> Function($$InventoryItemsTableFilterComposer f) f,
  ) {
    final $$InventoryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableFilterComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StorageLocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $StorageLocationsTable> {
  $$StorageLocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StorageLocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StorageLocationsTable> {
  $$StorageLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StorageLocationKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> inventoryItemsRefs<T extends Object>(
    Expression<T> Function($$InventoryItemsTableAnnotationComposer a) f,
  ) {
    final $$InventoryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StorageLocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StorageLocationsTable,
          StorageLocationRow,
          $$StorageLocationsTableFilterComposer,
          $$StorageLocationsTableOrderingComposer,
          $$StorageLocationsTableAnnotationComposer,
          $$StorageLocationsTableCreateCompanionBuilder,
          $$StorageLocationsTableUpdateCompanionBuilder,
          (StorageLocationRow, $$StorageLocationsTableReferences),
          StorageLocationRow,
          PrefetchHooks Function({bool inventoryItemsRefs})
        > {
  $$StorageLocationsTableTableManager(
    _$AppDatabase db,
    $StorageLocationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StorageLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StorageLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StorageLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<StorageLocationKind> kind = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StorageLocationsCompanion(
                id: id,
                name: name,
                kind: kind,
                sortOrder: sortOrder,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required StorageLocationKind kind,
                Value<int> sortOrder = const Value.absent(),
                required DateTime createdAt,
              }) => StorageLocationsCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                sortOrder: sortOrder,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StorageLocationsTable, StorageLocationRow>(
                    table,
                  ),
                  $$StorageLocationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (inventoryItemsRefs) db.inventoryItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (inventoryItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      StorageLocationRow,
                      $StorageLocationsTable,
                      InventoryItemRow,
                      $InventoryItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$StorageLocationsTableReferences
                          ._inventoryItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$StorageLocationsTableReferences(
                            db,
                            table,
                            p0,
                          ).inventoryItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'location_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$StorageLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StorageLocationsTable,
      StorageLocationRow,
      $$StorageLocationsTableFilterComposer,
      $$StorageLocationsTableOrderingComposer,
      $$StorageLocationsTableAnnotationComposer,
      $$StorageLocationsTableCreateCompanionBuilder,
      $$StorageLocationsTableUpdateCompanionBuilder,
      (StorageLocationRow, $$StorageLocationsTableReferences),
      StorageLocationRow,
      PrefetchHooks Function({bool inventoryItemsRefs})
    >;
typedef $$DecksTableCreateCompanionBuilder = DecksCompanion Function({
  Value<int> id,
  required String name,
  required DeckFormat format,
  Value<List<MtgColor>> colors,
  Value<List<String>> commanderNames,
  required DeckSource source,
  Value<String?> sourceUrl,
  Value<int?> bracket,
  Value<bool> protectCards,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$DecksTableUpdateCompanionBuilder = DecksCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<DeckFormat> format,
  Value<List<MtgColor>> colors,
  Value<List<String>> commanderNames,
  Value<DeckSource> source,
  Value<String?> sourceUrl,
  Value<int?> bracket,
  Value<bool> protectCards,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$DecksTableReferences
    extends BaseReferences<_$AppDatabase, $DecksTable, DeckRow> {
  $$DecksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$InventoryItemsTable, List<InventoryItemRow>>
  _inventoryItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.inventoryItems,
    aliasName: 'decks__id__inventory_items__deck_id',
  );

  $$InventoryItemsTableProcessedTableManager get inventoryItemsRefs {
    final manager = $$InventoryItemsTableTableManager(
      $_db,
      $_db.inventoryItems,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_inventoryItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DeckEntriesTable, List<DeckEntryRow>>
  _deckEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.deckEntries,
    aliasName: 'decks__id__deck_entries__deck_id',
  );

  $$DeckEntriesTableProcessedTableManager get deckEntriesRefs {
    final manager = $$DeckEntriesTableTableManager(
      $_db,
      $_db.deckEntries,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_deckEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DecksTableFilterComposer extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DeckFormat, DeckFormat, String> get format =>
      $composableBuilder(
        column: $table.format,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<MtgColor>, List<MtgColor>, String>
  get colors => $composableBuilder(
    column: $table.colors,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get commanderNames => $composableBuilder(
    column: $table.commanderNames,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DeckSource, DeckSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bracket => $composableBuilder(
    column: $table.bracket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get protectCards => $composableBuilder(
    column: $table.protectCards,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> inventoryItemsRefs(
    Expression<bool> Function($$InventoryItemsTableFilterComposer f) f,
  ) {
    final $$InventoryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableFilterComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deckEntriesRefs(
    Expression<bool> Function($$DeckEntriesTableFilterComposer f) f,
  ) {
    final $$DeckEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deckEntries,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckEntriesTableFilterComposer(
            $db: $db,
            $table: $db.deckEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DecksTableOrderingComposer
    extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colors => $composableBuilder(
    column: $table.colors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commanderNames => $composableBuilder(
    column: $table.commanderNames,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bracket => $composableBuilder(
    column: $table.bracket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get protectCards => $composableBuilder(
    column: $table.protectCards,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DeckFormat, String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<MtgColor>, String> get colors =>
      $composableBuilder(column: $table.colors, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get commanderNames =>
      $composableBuilder(
        column: $table.commanderNames,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DeckSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<int> get bracket =>
      $composableBuilder(column: $table.bracket, builder: (column) => column);

  GeneratedColumn<bool> get protectCards => $composableBuilder(
    column: $table.protectCards,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> inventoryItemsRefs<T extends Object>(
    Expression<T> Function($$InventoryItemsTableAnnotationComposer a) f,
  ) {
    final $$InventoryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> deckEntriesRefs<T extends Object>(
    Expression<T> Function($$DeckEntriesTableAnnotationComposer a) f,
  ) {
    final $$DeckEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deckEntries,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.deckEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DecksTable,
          DeckRow,
          $$DecksTableFilterComposer,
          $$DecksTableOrderingComposer,
          $$DecksTableAnnotationComposer,
          $$DecksTableCreateCompanionBuilder,
          $$DecksTableUpdateCompanionBuilder,
          (DeckRow, $$DecksTableReferences),
          DeckRow,
          PrefetchHooks Function({
            bool inventoryItemsRefs,
            bool deckEntriesRefs,
          })
        > {
  $$DecksTableTableManager(_$AppDatabase db, $DecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DeckFormat> format = const Value.absent(),
                Value<List<MtgColor>> colors = const Value.absent(),
                Value<List<String>> commanderNames = const Value.absent(),
                Value<DeckSource> source = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<int?> bracket = const Value.absent(),
                Value<bool> protectCards = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DecksCompanion(
                id: id,
                name: name,
                format: format,
                colors: colors,
                commanderNames: commanderNames,
                source: source,
                sourceUrl: sourceUrl,
                bracket: bracket,
                protectCards: protectCards,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DeckFormat format,
                Value<List<MtgColor>> colors = const Value.absent(),
                Value<List<String>> commanderNames = const Value.absent(),
                required DeckSource source,
                Value<String?> sourceUrl = const Value.absent(),
                Value<int?> bracket = const Value.absent(),
                Value<bool> protectCards = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => DecksCompanion.insert(
                id: id,
                name: name,
                format: format,
                colors: colors,
                commanderNames: commanderNames,
                source: source,
                sourceUrl: sourceUrl,
                bracket: bracket,
                protectCards: protectCards,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DecksTable, DeckRow>(table),
                  $$DecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({inventoryItemsRefs = false, deckEntriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (inventoryItemsRefs) db.inventoryItems,
                    if (deckEntriesRefs) db.deckEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (inventoryItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          DeckRow,
                          $DecksTable,
                          InventoryItemRow,
                          $InventoryItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DecksTableReferences
                              ._inventoryItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DecksTableReferences(
                                db,
                                table,
                                p0,
                              ).inventoryItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deck_id',
                          typedResults: items,
                        ),
                      if (deckEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          DeckRow,
                          $DecksTable,
                          DeckEntryRow,
                          $DeckEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DecksTableReferences
                              ._deckEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DecksTableReferences(
                                db,
                                table,
                                p0,
                              ).deckEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deck_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DecksTable,
      DeckRow,
      $$DecksTableFilterComposer,
      $$DecksTableOrderingComposer,
      $$DecksTableAnnotationComposer,
      $$DecksTableCreateCompanionBuilder,
      $$DecksTableUpdateCompanionBuilder,
      (DeckRow, $$DecksTableReferences),
      DeckRow,
      PrefetchHooks Function({bool inventoryItemsRefs, bool deckEntriesRefs})
    >;
typedef $$InventoryItemsTableCreateCompanionBuilder =
    InventoryItemsCompanion Function({
      Value<int> id,
      required String scryfallId,
      required String cardName,
      required String printJson,
      required CardLanguage language,
      Value<bool> foil,
      required Condition condition,
      Value<int?> locationId,
      Value<int?> page,
      Value<int> quantity,
      required ItemStatus status,
      Value<Money?> askingPrice,
      Value<Set<Marketplace>> sellOn,
      Value<int?> deckId,
      Value<String?> notes,
      required DateTime addedAt,
      required DateTime updatedAt,
    });
typedef $$InventoryItemsTableUpdateCompanionBuilder =
    InventoryItemsCompanion Function({
      Value<int> id,
      Value<String> scryfallId,
      Value<String> cardName,
      Value<String> printJson,
      Value<CardLanguage> language,
      Value<bool> foil,
      Value<Condition> condition,
      Value<int?> locationId,
      Value<int?> page,
      Value<int> quantity,
      Value<ItemStatus> status,
      Value<Money?> askingPrice,
      Value<Set<Marketplace>> sellOn,
      Value<int?> deckId,
      Value<String?> notes,
      Value<DateTime> addedAt,
      Value<DateTime> updatedAt,
    });

final class $$InventoryItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $InventoryItemsTable, InventoryItemRow> {
  $$InventoryItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StorageLocationsTable _locationIdTable(_$AppDatabase db) => db
      .storageLocations
      .createAlias('inventory_items__location_id__storage_locations__id');

  $$StorageLocationsTableProcessedTableManager? get locationId {
    final $_column = $_itemColumn<int>('location_id');
    if ($_column == null) return null;
    final manager = $$StorageLocationsTableTableManager(
      $_db,
      $_db.storageLocations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_locationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DecksTable _deckIdTable(_$AppDatabase db) =>
      db.decks.createAlias('inventory_items__deck_id__decks__id');

  $$DecksTableProcessedTableManager? get deckId {
    final $_column = $_itemColumn<int>('deck_id');
    if ($_column == null) return null;
    final manager = $$DecksTableTableManager(
      $_db,
      $_db.decks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deckIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ListingsTable, List<ListingRow>>
  _listingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.listings,
    aliasName: 'inventory_items__id__listings__inventory_item_id',
  );

  $$ListingsTableProcessedTableManager get listingsRefs {
    final manager = $$ListingsTableTableManager(
      $_db,
      $_db.listings,
    ).filter((f) => f.inventoryItemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_listingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SaleEventsTable, List<SaleEventRow>>
  _saleEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.saleEvents,
    aliasName: 'inventory_items__id__sale_events__inventory_item_id',
  );

  $$SaleEventsTableProcessedTableManager get saleEventsRefs {
    final manager = $$SaleEventsTableTableManager(
      $_db,
      $_db.saleEvents,
    ).filter((f) => f.inventoryItemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InventoryItemsTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryItemsTable> {
  $$InventoryItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardName => $composableBuilder(
    column: $table.cardName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get printJson => $composableBuilder(
    column: $table.printJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CardLanguage, CardLanguage, String>
  get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get foil => $composableBuilder(
    column: $table.foil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Condition, Condition, String> get condition =>
      $composableBuilder(
        column: $table.condition,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ItemStatus, ItemStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get askingPrice =>
      $composableBuilder(
        column: $table.askingPrice,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Set<Marketplace>, Set<Marketplace>, String>
  get sellOn => $composableBuilder(
    column: $table.sellOn,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StorageLocationsTableFilterComposer get locationId {
    final $$StorageLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableFilterComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DecksTableFilterComposer get deckId {
    final $$DecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableFilterComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> listingsRefs(
    Expression<bool> Function($$ListingsTableFilterComposer f) f,
  ) {
    final $$ListingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.inventoryItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableFilterComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> saleEventsRefs(
    Expression<bool> Function($$SaleEventsTableFilterComposer f) f,
  ) {
    final $$SaleEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleEvents,
      getReferencedColumn: (t) => t.inventoryItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleEventsTableFilterComposer(
            $db: $db,
            $table: $db.saleEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InventoryItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryItemsTable> {
  $$InventoryItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardName => $composableBuilder(
    column: $table.cardName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get printJson => $composableBuilder(
    column: $table.printJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get foil => $composableBuilder(
    column: $table.foil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get askingPrice => $composableBuilder(
    column: $table.askingPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sellOn => $composableBuilder(
    column: $table.sellOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StorageLocationsTableOrderingComposer get locationId {
    final $$StorageLocationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableOrderingComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DecksTableOrderingComposer get deckId {
    final $$DecksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableOrderingComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryItemsTable> {
  $$InventoryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cardName =>
      $composableBuilder(column: $table.cardName, builder: (column) => column);

  GeneratedColumn<String> get printJson =>
      $composableBuilder(column: $table.printJson, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CardLanguage, String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<bool> get foil =>
      $composableBuilder(column: $table.foil, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Condition, String> get condition =>
      $composableBuilder(column: $table.condition, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ItemStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get askingPrice =>
      $composableBuilder(
        column: $table.askingPrice,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Set<Marketplace>, String> get sellOn =>
      $composableBuilder(column: $table.sellOn, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$StorageLocationsTableAnnotationComposer get locationId {
    final $$StorageLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DecksTableAnnotationComposer get deckId {
    final $$DecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableAnnotationComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> listingsRefs<T extends Object>(
    Expression<T> Function($$ListingsTableAnnotationComposer a) f,
  ) {
    final $$ListingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.inventoryItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableAnnotationComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> saleEventsRefs<T extends Object>(
    Expression<T> Function($$SaleEventsTableAnnotationComposer a) f,
  ) {
    final $$SaleEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleEvents,
      getReferencedColumn: (t) => t.inventoryItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InventoryItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryItemsTable,
          InventoryItemRow,
          $$InventoryItemsTableFilterComposer,
          $$InventoryItemsTableOrderingComposer,
          $$InventoryItemsTableAnnotationComposer,
          $$InventoryItemsTableCreateCompanionBuilder,
          $$InventoryItemsTableUpdateCompanionBuilder,
          (InventoryItemRow, $$InventoryItemsTableReferences),
          InventoryItemRow,
          PrefetchHooks Function({
            bool locationId,
            bool deckId,
            bool listingsRefs,
            bool saleEventsRefs,
          })
        > {
  $$InventoryItemsTableTableManager(
    _$AppDatabase db,
    $InventoryItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> scryfallId = const Value.absent(),
                Value<String> cardName = const Value.absent(),
                Value<String> printJson = const Value.absent(),
                Value<CardLanguage> language = const Value.absent(),
                Value<bool> foil = const Value.absent(),
                Value<Condition> condition = const Value.absent(),
                Value<int?> locationId = const Value.absent(),
                Value<int?> page = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<ItemStatus> status = const Value.absent(),
                Value<Money?> askingPrice = const Value.absent(),
                Value<Set<Marketplace>> sellOn = const Value.absent(),
                Value<int?> deckId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => InventoryItemsCompanion(
                id: id,
                scryfallId: scryfallId,
                cardName: cardName,
                printJson: printJson,
                language: language,
                foil: foil,
                condition: condition,
                locationId: locationId,
                page: page,
                quantity: quantity,
                status: status,
                askingPrice: askingPrice,
                sellOn: sellOn,
                deckId: deckId,
                notes: notes,
                addedAt: addedAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String scryfallId,
                required String cardName,
                required String printJson,
                required CardLanguage language,
                Value<bool> foil = const Value.absent(),
                required Condition condition,
                Value<int?> locationId = const Value.absent(),
                Value<int?> page = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                required ItemStatus status,
                Value<Money?> askingPrice = const Value.absent(),
                Value<Set<Marketplace>> sellOn = const Value.absent(),
                Value<int?> deckId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime addedAt,
                required DateTime updatedAt,
              }) => InventoryItemsCompanion.insert(
                id: id,
                scryfallId: scryfallId,
                cardName: cardName,
                printJson: printJson,
                language: language,
                foil: foil,
                condition: condition,
                locationId: locationId,
                page: page,
                quantity: quantity,
                status: status,
                askingPrice: askingPrice,
                sellOn: sellOn,
                deckId: deckId,
                notes: notes,
                addedAt: addedAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InventoryItemsTable, InventoryItemRow>(table),
                  $$InventoryItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                locationId = false,
                deckId = false,
                listingsRefs = false,
                saleEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (listingsRefs) db.listings,
                    if (saleEventsRefs) db.saleEvents,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (locationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.locationId,
                            referencedTable: $$InventoryItemsTableReferences
                                ._locationIdTable(db),
                            referencedColumn: $$InventoryItemsTableReferences
                                ._locationIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (deckId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.deckId,
                            referencedTable: $$InventoryItemsTableReferences
                                ._deckIdTable(db),
                            referencedColumn: $$InventoryItemsTableReferences
                                ._deckIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (listingsRefs)
                        await $_getPrefetchedDataByColumns<
                          InventoryItemRow,
                          $InventoryItemsTable,
                          ListingRow,
                          $ListingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoryItemsTableReferences
                              ._listingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoryItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).listingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_item_id',
                          typedResults: items,
                        ),
                      if (saleEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          InventoryItemRow,
                          $InventoryItemsTable,
                          SaleEventRow,
                          $SaleEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InventoryItemsTableReferences
                              ._saleEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InventoryItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).saleEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'inventory_item_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InventoryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryItemsTable,
      InventoryItemRow,
      $$InventoryItemsTableFilterComposer,
      $$InventoryItemsTableOrderingComposer,
      $$InventoryItemsTableAnnotationComposer,
      $$InventoryItemsTableCreateCompanionBuilder,
      $$InventoryItemsTableUpdateCompanionBuilder,
      (InventoryItemRow, $$InventoryItemsTableReferences),
      InventoryItemRow,
      PrefetchHooks Function({
        bool locationId,
        bool deckId,
        bool listingsRefs,
        bool saleEventsRefs,
      })
    >;
typedef $$DeckEntriesTableCreateCompanionBuilder =
    DeckEntriesCompanion Function({
      Value<int> id,
      required int deckId,
      required String cardName,
      Value<int> quantity,
      required DeckSection section,
      Value<String?> scryfallId,
      Value<String?> setCode,
      Value<String?> collectorNumber,
      Value<bool> foil,
    });
typedef $$DeckEntriesTableUpdateCompanionBuilder =
    DeckEntriesCompanion Function({
      Value<int> id,
      Value<int> deckId,
      Value<String> cardName,
      Value<int> quantity,
      Value<DeckSection> section,
      Value<String?> scryfallId,
      Value<String?> setCode,
      Value<String?> collectorNumber,
      Value<bool> foil,
    });

final class $$DeckEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $DeckEntriesTable, DeckEntryRow> {
  $$DeckEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DecksTable _deckIdTable(_$AppDatabase db) =>
      db.decks.createAlias('deck_entries__deck_id__decks__id');

  $$DecksTableProcessedTableManager get deckId {
    final $_column = $_itemColumn<int>('deck_id')!;

    final manager = $$DecksTableTableManager(
      $_db,
      $_db.decks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deckIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeckEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $DeckEntriesTable> {
  $$DeckEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardName => $composableBuilder(
    column: $table.cardName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DeckSection, DeckSection, String>
  get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setCode => $composableBuilder(
    column: $table.setCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get foil => $composableBuilder(
    column: $table.foil,
    builder: (column) => ColumnFilters(column),
  );

  $$DecksTableFilterComposer get deckId {
    final $$DecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableFilterComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $DeckEntriesTable> {
  $$DeckEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardName => $composableBuilder(
    column: $table.cardName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setCode => $composableBuilder(
    column: $table.setCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get foil => $composableBuilder(
    column: $table.foil,
    builder: (column) => ColumnOrderings(column),
  );

  $$DecksTableOrderingComposer get deckId {
    final $$DecksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableOrderingComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeckEntriesTable> {
  $$DeckEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cardName =>
      $composableBuilder(column: $table.cardName, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DeckSection, String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get setCode =>
      $composableBuilder(column: $table.setCode, builder: (column) => column);

  GeneratedColumn<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get foil =>
      $composableBuilder(column: $table.foil, builder: (column) => column);

  $$DecksTableAnnotationComposer get deckId {
    final $$DecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableAnnotationComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeckEntriesTable,
          DeckEntryRow,
          $$DeckEntriesTableFilterComposer,
          $$DeckEntriesTableOrderingComposer,
          $$DeckEntriesTableAnnotationComposer,
          $$DeckEntriesTableCreateCompanionBuilder,
          $$DeckEntriesTableUpdateCompanionBuilder,
          (DeckEntryRow, $$DeckEntriesTableReferences),
          DeckEntryRow,
          PrefetchHooks Function({bool deckId})
        > {
  $$DeckEntriesTableTableManager(_$AppDatabase db, $DeckEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeckEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeckEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeckEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> deckId = const Value.absent(),
                Value<String> cardName = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<DeckSection> section = const Value.absent(),
                Value<String?> scryfallId = const Value.absent(),
                Value<String?> setCode = const Value.absent(),
                Value<String?> collectorNumber = const Value.absent(),
                Value<bool> foil = const Value.absent(),
              }) => DeckEntriesCompanion(
                id: id,
                deckId: deckId,
                cardName: cardName,
                quantity: quantity,
                section: section,
                scryfallId: scryfallId,
                setCode: setCode,
                collectorNumber: collectorNumber,
                foil: foil,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int deckId,
                required String cardName,
                Value<int> quantity = const Value.absent(),
                required DeckSection section,
                Value<String?> scryfallId = const Value.absent(),
                Value<String?> setCode = const Value.absent(),
                Value<String?> collectorNumber = const Value.absent(),
                Value<bool> foil = const Value.absent(),
              }) => DeckEntriesCompanion.insert(
                id: id,
                deckId: deckId,
                cardName: cardName,
                quantity: quantity,
                section: section,
                scryfallId: scryfallId,
                setCode: setCode,
                collectorNumber: collectorNumber,
                foil: foil,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeckEntriesTable, DeckEntryRow>(table),
                  $$DeckEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deckId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (deckId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.deckId,
                        referencedTable: $$DeckEntriesTableReferences
                            ._deckIdTable(db),
                        referencedColumn: $$DeckEntriesTableReferences
                            ._deckIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DeckEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeckEntriesTable,
      DeckEntryRow,
      $$DeckEntriesTableFilterComposer,
      $$DeckEntriesTableOrderingComposer,
      $$DeckEntriesTableAnnotationComposer,
      $$DeckEntriesTableCreateCompanionBuilder,
      $$DeckEntriesTableUpdateCompanionBuilder,
      (DeckEntryRow, $$DeckEntriesTableReferences),
      DeckEntryRow,
      PrefetchHooks Function({bool deckId})
    >;
typedef $$PriceQuotesTableCreateCompanionBuilder =
    PriceQuotesCompanion Function({
      Value<int> id,
      required PriceSource source,
      required String cardKey,
      Value<bool> foil,
      Value<Money?> low,
      Value<Money?> trend,
      Value<Money?> avgRecent,
      Value<Money?> avg1,
      Value<Money?> avg7,
      Value<Money?> avg30,
      required DateTime fetchedAt,
    });
typedef $$PriceQuotesTableUpdateCompanionBuilder =
    PriceQuotesCompanion Function({
      Value<int> id,
      Value<PriceSource> source,
      Value<String> cardKey,
      Value<bool> foil,
      Value<Money?> low,
      Value<Money?> trend,
      Value<Money?> avgRecent,
      Value<Money?> avg1,
      Value<Money?> avg7,
      Value<Money?> avg30,
      Value<DateTime> fetchedAt,
    });

class $$PriceQuotesTableFilterComposer
    extends Composer<_$AppDatabase, $PriceQuotesTable> {
  $$PriceQuotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PriceSource, PriceSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get cardKey => $composableBuilder(
    column: $table.cardKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get foil => $composableBuilder(
    column: $table.foil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Money?, Money, int> get low =>
      $composableBuilder(
        column: $table.low,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get trend =>
      $composableBuilder(
        column: $table.trend,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avgRecent =>
      $composableBuilder(
        column: $table.avgRecent,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avg1 =>
      $composableBuilder(
        column: $table.avg1,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avg7 =>
      $composableBuilder(
        column: $table.avg7,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avg30 =>
      $composableBuilder(
        column: $table.avg30,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PriceQuotesTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceQuotesTable> {
  $$PriceQuotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardKey => $composableBuilder(
    column: $table.cardKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get foil => $composableBuilder(
    column: $table.foil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get low => $composableBuilder(
    column: $table.low,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trend => $composableBuilder(
    column: $table.trend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avgRecent => $composableBuilder(
    column: $table.avgRecent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avg1 => $composableBuilder(
    column: $table.avg1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avg7 => $composableBuilder(
    column: $table.avg7,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avg30 => $composableBuilder(
    column: $table.avg30,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PriceQuotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceQuotesTable> {
  $$PriceQuotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PriceSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get cardKey =>
      $composableBuilder(column: $table.cardKey, builder: (column) => column);

  GeneratedColumn<bool> get foil =>
      $composableBuilder(column: $table.foil, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get low =>
      $composableBuilder(column: $table.low, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get trend =>
      $composableBuilder(column: $table.trend, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avgRecent =>
      $composableBuilder(column: $table.avgRecent, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avg1 =>
      $composableBuilder(column: $table.avg1, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avg7 =>
      $composableBuilder(column: $table.avg7, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avg30 =>
      $composableBuilder(column: $table.avg30, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$PriceQuotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceQuotesTable,
          PriceQuoteRow,
          $$PriceQuotesTableFilterComposer,
          $$PriceQuotesTableOrderingComposer,
          $$PriceQuotesTableAnnotationComposer,
          $$PriceQuotesTableCreateCompanionBuilder,
          $$PriceQuotesTableUpdateCompanionBuilder,
          (
            PriceQuoteRow,
            BaseReferences<_$AppDatabase, $PriceQuotesTable, PriceQuoteRow>,
          ),
          PriceQuoteRow,
          PrefetchHooks Function()
        > {
  $$PriceQuotesTableTableManager(_$AppDatabase db, $PriceQuotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceQuotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceQuotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceQuotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<PriceSource> source = const Value.absent(),
                Value<String> cardKey = const Value.absent(),
                Value<bool> foil = const Value.absent(),
                Value<Money?> low = const Value.absent(),
                Value<Money?> trend = const Value.absent(),
                Value<Money?> avgRecent = const Value.absent(),
                Value<Money?> avg1 = const Value.absent(),
                Value<Money?> avg7 = const Value.absent(),
                Value<Money?> avg30 = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => PriceQuotesCompanion(
                id: id,
                source: source,
                cardKey: cardKey,
                foil: foil,
                low: low,
                trend: trend,
                avgRecent: avgRecent,
                avg1: avg1,
                avg7: avg7,
                avg30: avg30,
                fetchedAt: fetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required PriceSource source,
                required String cardKey,
                Value<bool> foil = const Value.absent(),
                Value<Money?> low = const Value.absent(),
                Value<Money?> trend = const Value.absent(),
                Value<Money?> avgRecent = const Value.absent(),
                Value<Money?> avg1 = const Value.absent(),
                Value<Money?> avg7 = const Value.absent(),
                Value<Money?> avg30 = const Value.absent(),
                required DateTime fetchedAt,
              }) => PriceQuotesCompanion.insert(
                id: id,
                source: source,
                cardKey: cardKey,
                foil: foil,
                low: low,
                trend: trend,
                avgRecent: avgRecent,
                avg1: avg1,
                avg7: avg7,
                avg30: avg30,
                fetchedAt: fetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PriceQuotesTable, PriceQuoteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PriceQuotesTable,
                    PriceQuoteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PriceQuotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceQuotesTable,
      PriceQuoteRow,
      $$PriceQuotesTableFilterComposer,
      $$PriceQuotesTableOrderingComposer,
      $$PriceQuotesTableAnnotationComposer,
      $$PriceQuotesTableCreateCompanionBuilder,
      $$PriceQuotesTableUpdateCompanionBuilder,
      (
        PriceQuoteRow,
        BaseReferences<_$AppDatabase, $PriceQuotesTable, PriceQuoteRow>,
      ),
      PriceQuoteRow,
      PrefetchHooks Function()
    >;
typedef $$CardmarketPriceGuideTableCreateCompanionBuilder =
    CardmarketPriceGuideCompanion Function({
      Value<int> idProduct,
      Value<Money?> low,
      Value<Money?> trend,
      Value<Money?> avg,
      Value<Money?> avg1,
      Value<Money?> avg7,
      Value<Money?> avg30,
      Value<Money?> lowFoil,
      Value<Money?> trendFoil,
      Value<Money?> avgFoil,
      Value<Money?> avg1Foil,
      Value<Money?> avg7Foil,
      Value<Money?> avg30Foil,
      required DateTime updatedAt,
    });
typedef $$CardmarketPriceGuideTableUpdateCompanionBuilder =
    CardmarketPriceGuideCompanion Function({
      Value<int> idProduct,
      Value<Money?> low,
      Value<Money?> trend,
      Value<Money?> avg,
      Value<Money?> avg1,
      Value<Money?> avg7,
      Value<Money?> avg30,
      Value<Money?> lowFoil,
      Value<Money?> trendFoil,
      Value<Money?> avgFoil,
      Value<Money?> avg1Foil,
      Value<Money?> avg7Foil,
      Value<Money?> avg30Foil,
      Value<DateTime> updatedAt,
    });

class $$CardmarketPriceGuideTableFilterComposer
    extends Composer<_$AppDatabase, $CardmarketPriceGuideTable> {
  $$CardmarketPriceGuideTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get idProduct => $composableBuilder(
    column: $table.idProduct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Money?, Money, int> get low =>
      $composableBuilder(
        column: $table.low,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get trend =>
      $composableBuilder(
        column: $table.trend,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avg =>
      $composableBuilder(
        column: $table.avg,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avg1 =>
      $composableBuilder(
        column: $table.avg1,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avg7 =>
      $composableBuilder(
        column: $table.avg7,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avg30 =>
      $composableBuilder(
        column: $table.avg30,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get lowFoil =>
      $composableBuilder(
        column: $table.lowFoil,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get trendFoil =>
      $composableBuilder(
        column: $table.trendFoil,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avgFoil =>
      $composableBuilder(
        column: $table.avgFoil,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avg1Foil =>
      $composableBuilder(
        column: $table.avg1Foil,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avg7Foil =>
      $composableBuilder(
        column: $table.avg7Foil,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money?, Money, int> get avg30Foil =>
      $composableBuilder(
        column: $table.avg30Foil,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardmarketPriceGuideTableOrderingComposer
    extends Composer<_$AppDatabase, $CardmarketPriceGuideTable> {
  $$CardmarketPriceGuideTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get idProduct => $composableBuilder(
    column: $table.idProduct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get low => $composableBuilder(
    column: $table.low,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trend => $composableBuilder(
    column: $table.trend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avg => $composableBuilder(
    column: $table.avg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avg1 => $composableBuilder(
    column: $table.avg1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avg7 => $composableBuilder(
    column: $table.avg7,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avg30 => $composableBuilder(
    column: $table.avg30,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowFoil => $composableBuilder(
    column: $table.lowFoil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trendFoil => $composableBuilder(
    column: $table.trendFoil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avgFoil => $composableBuilder(
    column: $table.avgFoil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avg1Foil => $composableBuilder(
    column: $table.avg1Foil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avg7Foil => $composableBuilder(
    column: $table.avg7Foil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avg30Foil => $composableBuilder(
    column: $table.avg30Foil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardmarketPriceGuideTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardmarketPriceGuideTable> {
  $$CardmarketPriceGuideTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get idProduct =>
      $composableBuilder(column: $table.idProduct, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get low =>
      $composableBuilder(column: $table.low, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get trend =>
      $composableBuilder(column: $table.trend, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avg =>
      $composableBuilder(column: $table.avg, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avg1 =>
      $composableBuilder(column: $table.avg1, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avg7 =>
      $composableBuilder(column: $table.avg7, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avg30 =>
      $composableBuilder(column: $table.avg30, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get lowFoil =>
      $composableBuilder(column: $table.lowFoil, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get trendFoil =>
      $composableBuilder(column: $table.trendFoil, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avgFoil =>
      $composableBuilder(column: $table.avgFoil, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avg1Foil =>
      $composableBuilder(column: $table.avg1Foil, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avg7Foil =>
      $composableBuilder(column: $table.avg7Foil, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get avg30Foil =>
      $composableBuilder(column: $table.avg30Foil, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CardmarketPriceGuideTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardmarketPriceGuideTable,
          PriceGuideRow,
          $$CardmarketPriceGuideTableFilterComposer,
          $$CardmarketPriceGuideTableOrderingComposer,
          $$CardmarketPriceGuideTableAnnotationComposer,
          $$CardmarketPriceGuideTableCreateCompanionBuilder,
          $$CardmarketPriceGuideTableUpdateCompanionBuilder,
          (
            PriceGuideRow,
            BaseReferences<
              _$AppDatabase,
              $CardmarketPriceGuideTable,
              PriceGuideRow
            >,
          ),
          PriceGuideRow,
          PrefetchHooks Function()
        > {
  $$CardmarketPriceGuideTableTableManager(
    _$AppDatabase db,
    $CardmarketPriceGuideTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardmarketPriceGuideTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardmarketPriceGuideTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CardmarketPriceGuideTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> idProduct = const Value.absent(),
                Value<Money?> low = const Value.absent(),
                Value<Money?> trend = const Value.absent(),
                Value<Money?> avg = const Value.absent(),
                Value<Money?> avg1 = const Value.absent(),
                Value<Money?> avg7 = const Value.absent(),
                Value<Money?> avg30 = const Value.absent(),
                Value<Money?> lowFoil = const Value.absent(),
                Value<Money?> trendFoil = const Value.absent(),
                Value<Money?> avgFoil = const Value.absent(),
                Value<Money?> avg1Foil = const Value.absent(),
                Value<Money?> avg7Foil = const Value.absent(),
                Value<Money?> avg30Foil = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => CardmarketPriceGuideCompanion(
                idProduct: idProduct,
                low: low,
                trend: trend,
                avg: avg,
                avg1: avg1,
                avg7: avg7,
                avg30: avg30,
                lowFoil: lowFoil,
                trendFoil: trendFoil,
                avgFoil: avgFoil,
                avg1Foil: avg1Foil,
                avg7Foil: avg7Foil,
                avg30Foil: avg30Foil,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> idProduct = const Value.absent(),
                Value<Money?> low = const Value.absent(),
                Value<Money?> trend = const Value.absent(),
                Value<Money?> avg = const Value.absent(),
                Value<Money?> avg1 = const Value.absent(),
                Value<Money?> avg7 = const Value.absent(),
                Value<Money?> avg30 = const Value.absent(),
                Value<Money?> lowFoil = const Value.absent(),
                Value<Money?> trendFoil = const Value.absent(),
                Value<Money?> avgFoil = const Value.absent(),
                Value<Money?> avg1Foil = const Value.absent(),
                Value<Money?> avg7Foil = const Value.absent(),
                Value<Money?> avg30Foil = const Value.absent(),
                required DateTime updatedAt,
              }) => CardmarketPriceGuideCompanion.insert(
                idProduct: idProduct,
                low: low,
                trend: trend,
                avg: avg,
                avg1: avg1,
                avg7: avg7,
                avg30: avg30,
                lowFoil: lowFoil,
                trendFoil: trendFoil,
                avgFoil: avgFoil,
                avg1Foil: avg1Foil,
                avg7Foil: avg7Foil,
                avg30Foil: avg30Foil,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardmarketPriceGuideTable, PriceGuideRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CardmarketPriceGuideTable,
                    PriceGuideRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardmarketPriceGuideTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardmarketPriceGuideTable,
      PriceGuideRow,
      $$CardmarketPriceGuideTableFilterComposer,
      $$CardmarketPriceGuideTableOrderingComposer,
      $$CardmarketPriceGuideTableAnnotationComposer,
      $$CardmarketPriceGuideTableCreateCompanionBuilder,
      $$CardmarketPriceGuideTableUpdateCompanionBuilder,
      (
        PriceGuideRow,
        BaseReferences<
          _$AppDatabase,
          $CardmarketPriceGuideTable,
          PriceGuideRow
        >,
      ),
      PriceGuideRow,
      PrefetchHooks Function()
    >;
typedef $$MarketplaceFeesTableCreateCompanionBuilder =
    MarketplaceFeesCompanion Function({
      required Marketplace marketplace,
      required int percentBp,
      Value<Money> fixedFee,
      Value<Money> minFee,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MarketplaceFeesTableUpdateCompanionBuilder =
    MarketplaceFeesCompanion Function({
      Value<Marketplace> marketplace,
      Value<int> percentBp,
      Value<Money> fixedFee,
      Value<Money> minFee,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MarketplaceFeesTableFilterComposer
    extends Composer<_$AppDatabase, $MarketplaceFeesTable> {
  $$MarketplaceFeesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Marketplace, Marketplace, String>
  get marketplace => $composableBuilder(
    column: $table.marketplace,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get percentBp => $composableBuilder(
    column: $table.percentBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Money, Money, int> get fixedFee =>
      $composableBuilder(
        column: $table.fixedFee,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Money, Money, int> get minFee =>
      $composableBuilder(
        column: $table.minFee,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MarketplaceFeesTableOrderingComposer
    extends Composer<_$AppDatabase, $MarketplaceFeesTable> {
  $$MarketplaceFeesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get marketplace => $composableBuilder(
    column: $table.marketplace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percentBp => $composableBuilder(
    column: $table.percentBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedFee => $composableBuilder(
    column: $table.fixedFee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minFee => $composableBuilder(
    column: $table.minFee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MarketplaceFeesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MarketplaceFeesTable> {
  $$MarketplaceFeesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Marketplace, String> get marketplace =>
      $composableBuilder(
        column: $table.marketplace,
        builder: (column) => column,
      );

  GeneratedColumn<int> get percentBp =>
      $composableBuilder(column: $table.percentBp, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money, int> get fixedFee =>
      $composableBuilder(column: $table.fixedFee, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money, int> get minFee =>
      $composableBuilder(column: $table.minFee, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MarketplaceFeesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MarketplaceFeesTable,
          MarketplaceFeeRow,
          $$MarketplaceFeesTableFilterComposer,
          $$MarketplaceFeesTableOrderingComposer,
          $$MarketplaceFeesTableAnnotationComposer,
          $$MarketplaceFeesTableCreateCompanionBuilder,
          $$MarketplaceFeesTableUpdateCompanionBuilder,
          (
            MarketplaceFeeRow,
            BaseReferences<
              _$AppDatabase,
              $MarketplaceFeesTable,
              MarketplaceFeeRow
            >,
          ),
          MarketplaceFeeRow,
          PrefetchHooks Function()
        > {
  $$MarketplaceFeesTableTableManager(
    _$AppDatabase db,
    $MarketplaceFeesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MarketplaceFeesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MarketplaceFeesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MarketplaceFeesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<Marketplace> marketplace = const Value.absent(),
                Value<int> percentBp = const Value.absent(),
                Value<Money> fixedFee = const Value.absent(),
                Value<Money> minFee = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MarketplaceFeesCompanion(
                marketplace: marketplace,
                percentBp: percentBp,
                fixedFee: fixedFee,
                minFee: minFee,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required Marketplace marketplace,
                required int percentBp,
                Value<Money> fixedFee = const Value.absent(),
                Value<Money> minFee = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MarketplaceFeesCompanion.insert(
                marketplace: marketplace,
                percentBp: percentBp,
                fixedFee: fixedFee,
                minFee: minFee,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MarketplaceFeesTable, MarketplaceFeeRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MarketplaceFeesTable,
                    MarketplaceFeeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MarketplaceFeesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MarketplaceFeesTable,
      MarketplaceFeeRow,
      $$MarketplaceFeesTableFilterComposer,
      $$MarketplaceFeesTableOrderingComposer,
      $$MarketplaceFeesTableAnnotationComposer,
      $$MarketplaceFeesTableCreateCompanionBuilder,
      $$MarketplaceFeesTableUpdateCompanionBuilder,
      (
        MarketplaceFeeRow,
        BaseReferences<_$AppDatabase, $MarketplaceFeesTable, MarketplaceFeeRow>,
      ),
      MarketplaceFeeRow,
      PrefetchHooks Function()
    >;
typedef $$ListingsTableCreateCompanionBuilder = ListingsCompanion Function({
  Value<int> id,
  required int inventoryItemId,
  required Marketplace marketplace,
  required Money price,
  Value<int> quantity,
  required ListingStatus status,
  Value<String?> externalId,
  Value<String?> payloadJson,
  Value<String?> errorMessage,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$ListingsTableUpdateCompanionBuilder = ListingsCompanion Function({
  Value<int> id,
  Value<int> inventoryItemId,
  Value<Marketplace> marketplace,
  Value<Money> price,
  Value<int> quantity,
  Value<ListingStatus> status,
  Value<String?> externalId,
  Value<String?> payloadJson,
  Value<String?> errorMessage,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$ListingsTableReferences
    extends BaseReferences<_$AppDatabase, $ListingsTable, ListingRow> {
  $$ListingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InventoryItemsTable _inventoryItemIdTable(_$AppDatabase db) => db
      .inventoryItems
      .createAlias('listings__inventory_item_id__inventory_items__id');

  $$InventoryItemsTableProcessedTableManager get inventoryItemId {
    final $_column = $_itemColumn<int>('inventory_item_id')!;

    final manager = $$InventoryItemsTableTableManager(
      $_db,
      $_db.inventoryItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ListingsTableFilterComposer
    extends Composer<_$AppDatabase, $ListingsTable> {
  $$ListingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Marketplace, Marketplace, String>
  get marketplace => $composableBuilder(
    column: $table.marketplace,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Money, Money, int> get price =>
      $composableBuilder(
        column: $table.price,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ListingStatus, ListingStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoryItemsTableFilterComposer get inventoryItemId {
    final $$InventoryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryItemId,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableFilterComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ListingsTable> {
  $$ListingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marketplace => $composableBuilder(
    column: $table.marketplace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoryItemsTableOrderingComposer get inventoryItemId {
    final $$InventoryItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryItemId,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableOrderingComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListingsTable> {
  $$ListingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Marketplace, String> get marketplace =>
      $composableBuilder(
        column: $table.marketplace,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Money, int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ListingStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InventoryItemsTableAnnotationComposer get inventoryItemId {
    final $$InventoryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryItemId,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListingsTable,
          ListingRow,
          $$ListingsTableFilterComposer,
          $$ListingsTableOrderingComposer,
          $$ListingsTableAnnotationComposer,
          $$ListingsTableCreateCompanionBuilder,
          $$ListingsTableUpdateCompanionBuilder,
          (ListingRow, $$ListingsTableReferences),
          ListingRow,
          PrefetchHooks Function({bool inventoryItemId})
        > {
  $$ListingsTableTableManager(_$AppDatabase db, $ListingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> inventoryItemId = const Value.absent(),
                Value<Marketplace> marketplace = const Value.absent(),
                Value<Money> price = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<ListingStatus> status = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<String?> payloadJson = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ListingsCompanion(
                id: id,
                inventoryItemId: inventoryItemId,
                marketplace: marketplace,
                price: price,
                quantity: quantity,
                status: status,
                externalId: externalId,
                payloadJson: payloadJson,
                errorMessage: errorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int inventoryItemId,
                required Marketplace marketplace,
                required Money price,
                Value<int> quantity = const Value.absent(),
                required ListingStatus status,
                Value<String?> externalId = const Value.absent(),
                Value<String?> payloadJson = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => ListingsCompanion.insert(
                id: id,
                inventoryItemId: inventoryItemId,
                marketplace: marketplace,
                price: price,
                quantity: quantity,
                status: status,
                externalId: externalId,
                payloadJson: payloadJson,
                errorMessage: errorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListingsTable, ListingRow>(table),
                  $$ListingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryItemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryItemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.inventoryItemId,
                        referencedTable: $$ListingsTableReferences
                            ._inventoryItemIdTable(db),
                        referencedColumn: $$ListingsTableReferences
                            ._inventoryItemIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ListingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListingsTable,
      ListingRow,
      $$ListingsTableFilterComposer,
      $$ListingsTableOrderingComposer,
      $$ListingsTableAnnotationComposer,
      $$ListingsTableCreateCompanionBuilder,
      $$ListingsTableUpdateCompanionBuilder,
      (ListingRow, $$ListingsTableReferences),
      ListingRow,
      PrefetchHooks Function({bool inventoryItemId})
    >;
typedef $$SaleEventsTableCreateCompanionBuilder = SaleEventsCompanion Function({
  Value<int> id,
  required Marketplace marketplace,
  Value<String?> externalOrderId,
  Value<int?> inventoryItemId,
  required String cardName,
  Value<int> quantity,
  Value<Money?> unitPrice,
  required DateTime soldAt,
  Value<bool> resolved,
  Value<DateTime?> resolvedAt,
});
typedef $$SaleEventsTableUpdateCompanionBuilder = SaleEventsCompanion Function({
  Value<int> id,
  Value<Marketplace> marketplace,
  Value<String?> externalOrderId,
  Value<int?> inventoryItemId,
  Value<String> cardName,
  Value<int> quantity,
  Value<Money?> unitPrice,
  Value<DateTime> soldAt,
  Value<bool> resolved,
  Value<DateTime?> resolvedAt,
});

final class $$SaleEventsTableReferences
    extends BaseReferences<_$AppDatabase, $SaleEventsTable, SaleEventRow> {
  $$SaleEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InventoryItemsTable _inventoryItemIdTable(_$AppDatabase db) => db
      .inventoryItems
      .createAlias('sale_events__inventory_item_id__inventory_items__id');

  $$InventoryItemsTableProcessedTableManager? get inventoryItemId {
    final $_column = $_itemColumn<int>('inventory_item_id');
    if ($_column == null) return null;
    final manager = $$InventoryItemsTableTableManager(
      $_db,
      $_db.inventoryItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_inventoryItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SaleEventsTableFilterComposer
    extends Composer<_$AppDatabase, $SaleEventsTable> {
  $$SaleEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Marketplace, Marketplace, String>
  get marketplace => $composableBuilder(
    column: $table.marketplace,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get externalOrderId => $composableBuilder(
    column: $table.externalOrderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardName => $composableBuilder(
    column: $table.cardName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Money?, Money, int> get unitPrice =>
      $composableBuilder(
        column: $table.unitPrice,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get soldAt => $composableBuilder(
    column: $table.soldAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get resolved => $composableBuilder(
    column: $table.resolved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InventoryItemsTableFilterComposer get inventoryItemId {
    final $$InventoryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryItemId,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableFilterComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $SaleEventsTable> {
  $$SaleEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marketplace => $composableBuilder(
    column: $table.marketplace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalOrderId => $composableBuilder(
    column: $table.externalOrderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardName => $composableBuilder(
    column: $table.cardName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get soldAt => $composableBuilder(
    column: $table.soldAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get resolved => $composableBuilder(
    column: $table.resolved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InventoryItemsTableOrderingComposer get inventoryItemId {
    final $$InventoryItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryItemId,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableOrderingComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SaleEventsTable> {
  $$SaleEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Marketplace, String> get marketplace =>
      $composableBuilder(
        column: $table.marketplace,
        builder: (column) => column,
      );

  GeneratedColumn<String> get externalOrderId => $composableBuilder(
    column: $table.externalOrderId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cardName =>
      $composableBuilder(column: $table.cardName, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Money?, int> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<DateTime> get soldAt =>
      $composableBuilder(column: $table.soldAt, builder: (column) => column);

  GeneratedColumn<bool> get resolved =>
      $composableBuilder(column: $table.resolved, builder: (column) => column);

  GeneratedColumn<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => column,
  );

  $$InventoryItemsTableAnnotationComposer get inventoryItemId {
    final $$InventoryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.inventoryItemId,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SaleEventsTable,
          SaleEventRow,
          $$SaleEventsTableFilterComposer,
          $$SaleEventsTableOrderingComposer,
          $$SaleEventsTableAnnotationComposer,
          $$SaleEventsTableCreateCompanionBuilder,
          $$SaleEventsTableUpdateCompanionBuilder,
          (SaleEventRow, $$SaleEventsTableReferences),
          SaleEventRow,
          PrefetchHooks Function({bool inventoryItemId})
        > {
  $$SaleEventsTableTableManager(_$AppDatabase db, $SaleEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Marketplace> marketplace = const Value.absent(),
                Value<String?> externalOrderId = const Value.absent(),
                Value<int?> inventoryItemId = const Value.absent(),
                Value<String> cardName = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<Money?> unitPrice = const Value.absent(),
                Value<DateTime> soldAt = const Value.absent(),
                Value<bool> resolved = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
              }) => SaleEventsCompanion(
                id: id,
                marketplace: marketplace,
                externalOrderId: externalOrderId,
                inventoryItemId: inventoryItemId,
                cardName: cardName,
                quantity: quantity,
                unitPrice: unitPrice,
                soldAt: soldAt,
                resolved: resolved,
                resolvedAt: resolvedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required Marketplace marketplace,
                Value<String?> externalOrderId = const Value.absent(),
                Value<int?> inventoryItemId = const Value.absent(),
                required String cardName,
                Value<int> quantity = const Value.absent(),
                Value<Money?> unitPrice = const Value.absent(),
                required DateTime soldAt,
                Value<bool> resolved = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
              }) => SaleEventsCompanion.insert(
                id: id,
                marketplace: marketplace,
                externalOrderId: externalOrderId,
                inventoryItemId: inventoryItemId,
                cardName: cardName,
                quantity: quantity,
                unitPrice: unitPrice,
                soldAt: soldAt,
                resolved: resolved,
                resolvedAt: resolvedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SaleEventsTable, SaleEventRow>(table),
                  $$SaleEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryItemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (inventoryItemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.inventoryItemId,
                        referencedTable: $$SaleEventsTableReferences
                            ._inventoryItemIdTable(db),
                        referencedColumn: $$SaleEventsTableReferences
                            ._inventoryItemIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SaleEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SaleEventsTable,
      SaleEventRow,
      $$SaleEventsTableFilterComposer,
      $$SaleEventsTableOrderingComposer,
      $$SaleEventsTableAnnotationComposer,
      $$SaleEventsTableCreateCompanionBuilder,
      $$SaleEventsTableUpdateCompanionBuilder,
      (SaleEventRow, $$SaleEventsTableReferences),
      SaleEventRow,
      PrefetchHooks Function({bool inventoryItemId})
    >;
typedef $$CardTraderBlueprintsTableCreateCompanionBuilder =
    CardTraderBlueprintsCompanion Function({
      required String scryfallId,
      required int blueprintId,
      Value<int?> expansionId,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CardTraderBlueprintsTableUpdateCompanionBuilder =
    CardTraderBlueprintsCompanion Function({
      Value<String> scryfallId,
      Value<int> blueprintId,
      Value<int?> expansionId,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CardTraderBlueprintsTableFilterComposer
    extends Composer<_$AppDatabase, $CardTraderBlueprintsTable> {
  $$CardTraderBlueprintsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get blueprintId => $composableBuilder(
    column: $table.blueprintId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expansionId => $composableBuilder(
    column: $table.expansionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardTraderBlueprintsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardTraderBlueprintsTable> {
  $$CardTraderBlueprintsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get blueprintId => $composableBuilder(
    column: $table.blueprintId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expansionId => $composableBuilder(
    column: $table.expansionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardTraderBlueprintsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardTraderBlueprintsTable> {
  $$CardTraderBlueprintsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scryfallId => $composableBuilder(
    column: $table.scryfallId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get blueprintId => $composableBuilder(
    column: $table.blueprintId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expansionId => $composableBuilder(
    column: $table.expansionId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CardTraderBlueprintsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardTraderBlueprintsTable,
          CardTraderBlueprintRow,
          $$CardTraderBlueprintsTableFilterComposer,
          $$CardTraderBlueprintsTableOrderingComposer,
          $$CardTraderBlueprintsTableAnnotationComposer,
          $$CardTraderBlueprintsTableCreateCompanionBuilder,
          $$CardTraderBlueprintsTableUpdateCompanionBuilder,
          (
            CardTraderBlueprintRow,
            BaseReferences<
              _$AppDatabase,
              $CardTraderBlueprintsTable,
              CardTraderBlueprintRow
            >,
          ),
          CardTraderBlueprintRow,
          PrefetchHooks Function()
        > {
  $$CardTraderBlueprintsTableTableManager(
    _$AppDatabase db,
    $CardTraderBlueprintsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardTraderBlueprintsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardTraderBlueprintsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CardTraderBlueprintsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> scryfallId = const Value.absent(),
                Value<int> blueprintId = const Value.absent(),
                Value<int?> expansionId = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardTraderBlueprintsCompanion(
                scryfallId: scryfallId,
                blueprintId: blueprintId,
                expansionId: expansionId,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scryfallId,
                required int blueprintId,
                Value<int?> expansionId = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CardTraderBlueprintsCompanion.insert(
                scryfallId: scryfallId,
                blueprintId: blueprintId,
                expansionId: expansionId,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CardTraderBlueprintsTable,
                    CardTraderBlueprintRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CardTraderBlueprintsTable,
                    CardTraderBlueprintRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardTraderBlueprintsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardTraderBlueprintsTable,
      CardTraderBlueprintRow,
      $$CardTraderBlueprintsTableFilterComposer,
      $$CardTraderBlueprintsTableOrderingComposer,
      $$CardTraderBlueprintsTableAnnotationComposer,
      $$CardTraderBlueprintsTableCreateCompanionBuilder,
      $$CardTraderBlueprintsTableUpdateCompanionBuilder,
      (
        CardTraderBlueprintRow,
        BaseReferences<
          _$AppDatabase,
          $CardTraderBlueprintsTable,
          CardTraderBlueprintRow
        >,
      ),
      CardTraderBlueprintRow,
      PrefetchHooks Function()
    >;
typedef $$AiDeckIdeasTableCreateCompanionBuilder =
    AiDeckIdeasCompanion Function({
      Value<int> id,
      required String requestJson,
      required String ideaJson,
      Value<String?> modelId,
      required DateTime createdAt,
    });
typedef $$AiDeckIdeasTableUpdateCompanionBuilder =
    AiDeckIdeasCompanion Function({
      Value<int> id,
      Value<String> requestJson,
      Value<String> ideaJson,
      Value<String?> modelId,
      Value<DateTime> createdAt,
    });

class $$AiDeckIdeasTableFilterComposer
    extends Composer<_$AppDatabase, $AiDeckIdeasTable> {
  $$AiDeckIdeasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestJson => $composableBuilder(
    column: $table.requestJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ideaJson => $composableBuilder(
    column: $table.ideaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiDeckIdeasTableOrderingComposer
    extends Composer<_$AppDatabase, $AiDeckIdeasTable> {
  $$AiDeckIdeasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestJson => $composableBuilder(
    column: $table.requestJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ideaJson => $composableBuilder(
    column: $table.ideaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiDeckIdeasTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiDeckIdeasTable> {
  $$AiDeckIdeasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get requestJson => $composableBuilder(
    column: $table.requestJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ideaJson =>
      $composableBuilder(column: $table.ideaJson, builder: (column) => column);

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AiDeckIdeasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiDeckIdeasTable,
          AiDeckIdeaRow,
          $$AiDeckIdeasTableFilterComposer,
          $$AiDeckIdeasTableOrderingComposer,
          $$AiDeckIdeasTableAnnotationComposer,
          $$AiDeckIdeasTableCreateCompanionBuilder,
          $$AiDeckIdeasTableUpdateCompanionBuilder,
          (
            AiDeckIdeaRow,
            BaseReferences<_$AppDatabase, $AiDeckIdeasTable, AiDeckIdeaRow>,
          ),
          AiDeckIdeaRow,
          PrefetchHooks Function()
        > {
  $$AiDeckIdeasTableTableManager(_$AppDatabase db, $AiDeckIdeasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiDeckIdeasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiDeckIdeasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiDeckIdeasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> requestJson = const Value.absent(),
                Value<String> ideaJson = const Value.absent(),
                Value<String?> modelId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AiDeckIdeasCompanion(
                id: id,
                requestJson: requestJson,
                ideaJson: ideaJson,
                modelId: modelId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String requestJson,
                required String ideaJson,
                Value<String?> modelId = const Value.absent(),
                required DateTime createdAt,
              }) => AiDeckIdeasCompanion.insert(
                id: id,
                requestJson: requestJson,
                ideaJson: ideaJson,
                modelId: modelId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiDeckIdeasTable, AiDeckIdeaRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AiDeckIdeasTable,
                    AiDeckIdeaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiDeckIdeasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiDeckIdeasTable,
      AiDeckIdeaRow,
      $$AiDeckIdeasTableFilterComposer,
      $$AiDeckIdeasTableOrderingComposer,
      $$AiDeckIdeasTableAnnotationComposer,
      $$AiDeckIdeasTableCreateCompanionBuilder,
      $$AiDeckIdeasTableUpdateCompanionBuilder,
      (
        AiDeckIdeaRow,
        BaseReferences<_$AppDatabase, $AiDeckIdeasTable, AiDeckIdeaRow>,
      ),
      AiDeckIdeaRow,
      PrefetchHooks Function()
    >;
typedef $$TodoDismissalsTableCreateCompanionBuilder =
    TodoDismissalsCompanion Function({
      required String todoId,
      required DateTime dismissedAt,
      Value<int> rowid,
    });
typedef $$TodoDismissalsTableUpdateCompanionBuilder =
    TodoDismissalsCompanion Function({
      Value<String> todoId,
      Value<DateTime> dismissedAt,
      Value<int> rowid,
    });

class $$TodoDismissalsTableFilterComposer
    extends Composer<_$AppDatabase, $TodoDismissalsTable> {
  $$TodoDismissalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get todoId => $composableBuilder(
    column: $table.todoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TodoDismissalsTableOrderingComposer
    extends Composer<_$AppDatabase, $TodoDismissalsTable> {
  $$TodoDismissalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get todoId => $composableBuilder(
    column: $table.todoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TodoDismissalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TodoDismissalsTable> {
  $$TodoDismissalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get todoId =>
      $composableBuilder(column: $table.todoId, builder: (column) => column);

  GeneratedColumn<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => column,
  );
}

class $$TodoDismissalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TodoDismissalsTable,
          TodoDismissalRow,
          $$TodoDismissalsTableFilterComposer,
          $$TodoDismissalsTableOrderingComposer,
          $$TodoDismissalsTableAnnotationComposer,
          $$TodoDismissalsTableCreateCompanionBuilder,
          $$TodoDismissalsTableUpdateCompanionBuilder,
          (
            TodoDismissalRow,
            BaseReferences<
              _$AppDatabase,
              $TodoDismissalsTable,
              TodoDismissalRow
            >,
          ),
          TodoDismissalRow,
          PrefetchHooks Function()
        > {
  $$TodoDismissalsTableTableManager(
    _$AppDatabase db,
    $TodoDismissalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodoDismissalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodoDismissalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodoDismissalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> todoId = const Value.absent(),
                Value<DateTime> dismissedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TodoDismissalsCompanion(
                todoId: todoId,
                dismissedAt: dismissedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String todoId,
                required DateTime dismissedAt,
                Value<int> rowid = const Value.absent(),
              }) => TodoDismissalsCompanion.insert(
                todoId: todoId,
                dismissedAt: dismissedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TodoDismissalsTable, TodoDismissalRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TodoDismissalsTable,
                    TodoDismissalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TodoDismissalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TodoDismissalsTable,
      TodoDismissalRow,
      $$TodoDismissalsTableFilterComposer,
      $$TodoDismissalsTableOrderingComposer,
      $$TodoDismissalsTableAnnotationComposer,
      $$TodoDismissalsTableCreateCompanionBuilder,
      $$TodoDismissalsTableUpdateCompanionBuilder,
      (
        TodoDismissalRow,
        BaseReferences<_$AppDatabase, $TodoDismissalsTable, TodoDismissalRow>,
      ),
      TodoDismissalRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedCardsTableTableManager get cachedCards =>
      $$CachedCardsTableTableManager(_db, _db.cachedCards);
  $$CardNamesTableTableManager get cardNames =>
      $$CardNamesTableTableManager(_db, _db.cardNames);
  $$CardSetsTableTableManager get cardSets =>
      $$CardSetsTableTableManager(_db, _db.cardSets);
  $$StorageLocationsTableTableManager get storageLocations =>
      $$StorageLocationsTableTableManager(_db, _db.storageLocations);
  $$DecksTableTableManager get decks =>
      $$DecksTableTableManager(_db, _db.decks);
  $$InventoryItemsTableTableManager get inventoryItems =>
      $$InventoryItemsTableTableManager(_db, _db.inventoryItems);
  $$DeckEntriesTableTableManager get deckEntries =>
      $$DeckEntriesTableTableManager(_db, _db.deckEntries);
  $$PriceQuotesTableTableManager get priceQuotes =>
      $$PriceQuotesTableTableManager(_db, _db.priceQuotes);
  $$CardmarketPriceGuideTableTableManager get cardmarketPriceGuide =>
      $$CardmarketPriceGuideTableTableManager(_db, _db.cardmarketPriceGuide);
  $$MarketplaceFeesTableTableManager get marketplaceFees =>
      $$MarketplaceFeesTableTableManager(_db, _db.marketplaceFees);
  $$ListingsTableTableManager get listings =>
      $$ListingsTableTableManager(_db, _db.listings);
  $$SaleEventsTableTableManager get saleEvents =>
      $$SaleEventsTableTableManager(_db, _db.saleEvents);
  $$CardTraderBlueprintsTableTableManager get cardTraderBlueprints =>
      $$CardTraderBlueprintsTableTableManager(_db, _db.cardTraderBlueprints);
  $$AiDeckIdeasTableTableManager get aiDeckIdeas =>
      $$AiDeckIdeasTableTableManager(_db, _db.aiDeckIdeas);
  $$TodoDismissalsTableTableManager get todoDismissals =>
      $$TodoDismissalsTableTableManager(_db, _db.todoDismissals);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
