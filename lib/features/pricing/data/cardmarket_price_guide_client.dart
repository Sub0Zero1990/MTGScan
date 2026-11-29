import 'package:dio/dio.dart';

/// Price guide pubblico di Cardmarket per Magic (game id 1), aggiornato una
/// volta al giorno. Verificato il 29/11/2026: HTTP 200, `application/json`,
/// ~27 MB, ~130.000 prodotti, supporta `ETag`.
const String kCardmarketPriceGuideUrl =
    'https://downloads.s3.cardmarket.com/productCatalog/priceGuide/price_guide_1.json';

/// Corpo di un download riuscito (letto in streaming).
class PriceGuideDownload {
  const PriceGuideDownload({required this.bytes, this.etag});

  final Stream<List<int>> bytes;
  final String? etag;
}

/// Client HTTP del price guide (nessuna autenticazione).
class CardmarketPriceGuideClient {
  CardmarketPriceGuideClient(this._dio, {this.url = kCardmarketPriceGuideUrl});

  /// Dio dedicato con timeout adatti a un file grande.
  factory CardmarketPriceGuideClient.standard() => CardmarketPriceGuideClient(
    Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 60),
        headers: {'User-Agent': 'MTGScanner/0.1'},
      ),
    ),
  );

  final Dio _dio;
  final String url;

  /// Scarica il file; con [etag] fa una richiesta condizionale e restituisce
  /// `null` se il file non è cambiato (HTTP 304).
  Future<PriceGuideDownload?> download({String? etag}) async {
    final response = await _dio.get<ResponseBody>(
      url,
      options: Options(
        responseType: ResponseType.stream,
        headers: {'Accept': 'application/json', 'If-None-Match': ?etag},
        validateStatus: (s) => s == 200 || s == 304,
      ),
    );
    if (response.statusCode == 304) return null;
    final body = response.data;
    if (body == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Price guide vuoto',
      );
    }
    return PriceGuideDownload(
      bytes: body.stream,
      etag: response.headers.value('etag'),
    );
  }
}
