import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/features/marketplace/data/cardtrader_api.dart';
import 'package:mtg_scanner/features/marketplace/data/cardtrader_client_impl.dart';
import 'package:mtg_scanner/features/marketplace/data/marketplace_dao.dart';

/// Fixture JSON di `test/features/marketplace/fixtures/cardtrader/`.
Object? ctFixture(String name) => jsonDecode(
  File('test/features/marketplace/fixtures/cardtrader/$name.json')
      .readAsStringSync(),
);

const String kTestToken = 'test-token-not-real';

/// Ambiente di test del client: Dio con adapter finto, DB in memoria,
/// SecureStore finto, attese registrate (nessuna attesa reale).
class CardTraderHarness {
  CardTraderHarness({String? token = kTestToken, AppDatabase? db})
    : db = db ?? AppDatabase(NativeDatabase.memory()),
      secure = FakeSecureStore({SecureKeys.cardTraderToken: ?token}) {
    adapter = DioAdapter(dio: dio);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.next(options);
        },
      ),
    );
    dao = MarketplaceDao(this.db);
    api = CardTraderApi(
      token: () => secure.read(SecureKeys.cardTraderToken),
      dio: dio,
      clock: () => now,
      sleep: _sleep,
    );
    client = CardTraderApiClient(
      secureStore: secure,
      dao: dao,
      api: api,
      clock: () => now,
      sleep: _sleep,
      jobPollInterval: const Duration(seconds: 2),
      maxJobPolls: 5,
    );
  }

  final AppDatabase db;
  final FakeSecureStore secure;
  final Dio dio = Dio();
  late final DioAdapter adapter;
  late final MarketplaceDao dao;
  late final CardTraderApi api;
  late final CardTraderApiClient client;
  final List<RequestOptions> requests = [];
  final List<Duration> sleeps = [];
  DateTime now = DateTime.utc(2026, 11, 29, 12);

  Future<void> _sleep(Duration d) async {
    sleeps.add(d);
    now = now.add(d);
  }

  Map<String, String> get auth => {'Authorization': 'Bearer $kTestToken'};

  List<String> get paths => [for (final r in requests) r.path];

  /// Catalogo minimo: espansioni + blueprint dei due set.
  void mockCatalog() {
    adapter
      ..onGet(
        '/expansions',
        (s) => s.reply(200, ctFixture('expansions')),
        headers: auth,
      )
      ..onGet(
        '/blueprints/export',
        (s) => s.reply(200, ctFixture('blueprints_4102')),
        queryParameters: {'expansion_id': 4102},
      )
      ..onGet(
        '/blueprints/export',
        (s) => s.reply(200, ctFixture('blueprints_3011')),
        queryParameters: {'expansion_id': 3011},
      );
  }

  Future<void> close() => db.close();
}

// Stampe di test (id Scryfall inventati, coerenti con le fixture).
const CardPrint ctRhystic = CardPrint(
  scryfallId: '0b7c1a3e-0000-4000-8000-00000000a001',
  oracleName: 'Rhystic Study',
  setCode: 'wot',
  setName: 'Enchanting Tales',
  collectorNumber: '23',
  cardmarketId: 727001,
  priceEur: Money(3850),
);

const CardPrint ctTithe = CardPrint(
  scryfallId: '0b7c1a3e-0000-4000-8000-00000000a002',
  oracleName: 'Smothering Tithe',
  setCode: 'wot',
  setName: 'Enchanting Tales',
  collectorNumber: '24',
);

/// Stampa italiana: id Scryfall diverso da quello del blueprint.
const CardPrint ctBoltIt = CardPrint(
  scryfallId: '0b7c1a3e-0000-4000-8000-0000000it187',
  oracleName: 'Lightning Bolt',
  printedName: 'Fulmine',
  setCode: 'clb',
  setName: "Commander Legends: Battle for Baldur's Gate",
  collectorNumber: '187',
  lang: CardLanguage.it,
  cardmarketId: 650187,
);

const CardPrint ctUnknownSet = CardPrint(
  scryfallId: '0b7c1a3e-0000-4000-8000-000000000zzz',
  oracleName: 'Mystery Card',
  setCode: 'zzz',
  setName: 'Unknown Set',
  collectorNumber: '1',
);

ListingRequest ctRequest(
  CardPrint card, {
  required int itemId,
  int quantity = 1,
  Money price = const Money(3850),
  Condition condition = Condition.nearMint,
  bool foil = false,
  CardLanguage? language,
}) => ListingRequest(
  inventoryItemId: itemId,
  cardPrint: card,
  language: language ?? card.lang,
  foil: foil,
  condition: condition,
  quantity: quantity,
  price: price,
);
