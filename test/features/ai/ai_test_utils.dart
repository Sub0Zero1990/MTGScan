import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';

/// Fixture JSON di `test/features/ai/fixtures/`.
String fixtureText(String name) =>
    File('test/features/ai/fixtures/$name').readAsStringSync();

Object? fixtureJson(String name) => jsonDecode(fixtureText(name));

/// Contenuto del messaggio dell'assistente di una fixture di chat.
String chatContent(String name) {
  final body = fixtureJson(name)! as Map<String, dynamic>;
  final choice = (body['choices'] as List).first as Map<String, dynamic>;
  return (choice['message'] as Map<String, dynamic>)['content'] as String;
}

CardPrint basicLand(String name, String color, {int eur = 5}) => CardPrint(
  scryfallId: 'test-basic-${name.toLowerCase()}',
  oracleName: name,
  setCode: 'fdn',
  setName: 'Foundations',
  collectorNumber: '27${name.length}',
  rarity: Rarity.common,
  colorIdentity: MtgColor.parseSymbols(color),
  typeLine: 'Basic Land — $name',
  priceEur: Money(eur),
  legalities: const {'commander': 'legal', 'modern': 'legal'},
);

final List<CardPrint> testBasics = [
  basicLand('Plains', 'W'),
  basicLand('Island', 'U'),
  basicLand('Swamp', 'B'),
  basicLand('Mountain', 'R'),
  basicLand('Forest', 'G'),
];

/// Catalogo demo + terre base.
FakeCatalogRepository testCatalog() =>
    FakeCatalogRepository(prints: [...DemoData.prints, ...testBasics]);

CardPrint printNamed(String name) =>
    [...DemoData.prints, ...testBasics].firstWhere((p) => p.oracleName == name);

int _nextItemId = 1;

InventoryItem item(
  CardPrint p, {
  int quantity = 1,
  ItemStatus status = ItemStatus.toKeep,
  StorageLocation? location,
  int? page,
  bool foil = false,
  CardLanguage language = CardLanguage.en,
  Condition condition = Condition.nearMint,
  Money? askingPrice,
}) => InventoryItem(
  id: _nextItemId++,
  cardPrint: p,
  language: language,
  foil: foil,
  condition: condition,
  location: location,
  page: page,
  quantity: quantity,
  status: status,
  askingPrice: askingPrice,
  addedAt: DemoData.now,
);

/// Inventario di prova per i calcoli locali:
/// Atraxa 1 (tenuta), Rhystic Study 1 e Smothering Tithe 1 (in vendita),
/// Sol Ring 1 (tenuta), Island 10 (tenute), Cyclonic Rift 1 (venduta).
FakeInventoryRepository testInventory() => FakeInventoryRepository(
  items: [
    item(DemoData.atraxa),
    item(DemoData.rhysticStudy, status: ItemStatus.toSell),
    item(DemoData.smotheringTithe, status: ItemStatus.toSell),
    item(DemoData.solRing),
    item(printNamed('Island'), quantity: 10),
    item(DemoData.cyclonicRift, status: ItemStatus.sold),
  ],
  locations: const [],
  clock: () => DemoData.now,
);

FakeDeckCompletionService testCompletion({
  FakeInventoryRepository? inventory,
  FakeCatalogRepository? catalog,
}) => FakeDeckCompletionService(
  decks: FakeDeckRepository(decks: const [], entries: const []),
  inventory: inventory ?? testInventory(),
  catalog: catalog ?? testCatalog(),
  prices: FakePriceService(clock: () => DemoData.now),
);

/// Adapter Dio con risposte in coda (per sequenze: errore e poi successo).
/// Registra le richieste ricevute.
class ScriptedAdapter implements HttpClientAdapter {
  ScriptedAdapter(this._responses);

  final List<(int, Object?)> _responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (_responses.isEmpty) throw StateError('nessuna risposta in coda');
    final (status, body) = _responses.removeAt(0);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio scriptedDio(ScriptedAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://openrouter.ai/api/v1'))
      ..httpClientAdapter = adapter;

Map<String, dynamic> requestBody(RequestOptions o) => o.data is String
    ? jsonDecode(o.data as String) as Map<String, dynamic>
    : Map<String, dynamic>.from(o.data as Map);
