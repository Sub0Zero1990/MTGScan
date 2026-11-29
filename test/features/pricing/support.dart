import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/domain/domain.dart';

/// Price guide Cardmarket reale (scaricato il 29/11/2026) ridotto a 16
/// prodotti: le stampe di Rhystic Study, casi con `trend` 0, chiavi foil
/// assenti, valori interi e una categoria diversa da 1.
const String kPriceGuideFixture =
    'test/features/pricing/fixtures/price_guide_1_trimmed.json';

String readPriceGuideFixture() => File(kPriceGuideFixture).readAsStringSync();

/// Adapter HTTP finto per Dio: risponde con [handler] e registra le
/// richieste. Nessuna rete.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

/// Corpo HTTP in più chunk piccoli (verifica il parsing in streaming).
ResponseBody chunkedBody(
  String text, {
  int statusCode = 200,
  int chunkSize = 97,
  Map<String, List<String>> headers = const {},
}) {
  final bytes = utf8.encode(text);
  Stream<Uint8List> chunks() async* {
    for (var i = 0; i < bytes.length; i += chunkSize) {
      final end = i + chunkSize > bytes.length ? bytes.length : i + chunkSize;
      yield Uint8List.fromList(bytes.sublist(i, end));
    }
  }

  return ResponseBody(chunks(), statusCode, headers: headers);
}

/// `CardTraderClient` che restituisce quotazioni prefissate e conta le
/// chiamate a `marketQuote`.
class StubCardTraderClient implements CardTraderClient {
  StubCardTraderClient({this.quote, this.error});

  PriceQuote? quote;
  Object? error;
  int calls = 0;

  @override
  Future<PriceQuote?> marketQuote(
    CardPrint card, {
    bool foil = false,
    Condition condition = Condition.nearMint,
  }) async {
    calls++;
    if (error != null) throw error!;
    return quote;
  }

  @override
  Future<bool> isConnected() async => true;

  @override
  Future<CardTraderAccount> connect(String token) => throw UnimplementedError();

  @override
  Future<void> disconnect() async {}

  @override
  Future<CardTraderAccount> info() => throw UnimplementedError();

  @override
  Future<ListingPreview> previewListings(List<ListingRequest> requests) =>
      throw UnimplementedError();

  @override
  Future<List<ListingResult>> publishListings(List<ListingRequest> requests) =>
      throw UnimplementedError();

  @override
  Future<List<MarketplaceOrder>> ordersSince(DateTime since) =>
      throw UnimplementedError();
}

/// Orologio controllabile.
class TestClock {
  TestClock(this.now);

  DateTime now;

  DateTime call() => now;

  void advance(Duration d) => now = now.add(d);
}
