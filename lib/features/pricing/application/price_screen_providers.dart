import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/streams.dart';

/// Scostamento dal trend entro cui il prezzo è "Allineato al mercato"
/// (basis point: 200 = ±2%).
const int kAlignedToleranceBp = 200;

/// Posizione di un prezzo rispetto al trend.
enum MarketPosition { aligned, above, below }

/// `null` se non c'è un trend con cui confrontare.
MarketPosition? marketPosition(Money price, Money? trend) {
  if (trend == null || trend.cents <= 0) return null;
  final diff = price.cents - trend.cents;
  if (diff.abs() * 10000 <= trend.cents * kAlignedToleranceBp) {
    return MarketPosition.aligned;
  }
  return diff > 0 ? MarketPosition.above : MarketPosition.below;
}

/// Dati della schermata Prezzo.
@immutable
class PriceScreenData {
  const PriceScreenData({
    required this.item,
    required this.snapshot,
    required this.suggested,
    required this.fees,
  });

  final InventoryItem item;

  /// Prezzi della copia (stampa + foil + condizione).
  final PriceSnapshot snapshot;

  /// Prezzo della strategia di default (`listings.defaultStrategy`).
  final Money? suggested;
  final FeeTable fees;

  /// Prezzo iniziale del campo: quello salvato, poi il suggerito, poi il
  /// riferimento.
  Money? get initialPrice =>
      item.askingPrice ?? suggested ?? snapshot.reference;
}

/// Riga d'inventario + prezzi + commissioni, aggiornati quando cambiano la
/// riga, i moltiplicatori di condizione o la tabella commissioni. `null` se
/// la riga non esiste.
final priceScreenDataProvider = StreamProvider.autoDispose
    .family<PriceScreenData?, int>((ref, itemId) {
      final inventory = ref.watch(inventoryRepositoryProvider);
      final prices = ref.watch(priceServiceProvider);
      final fees = ref.watch(feeCalculatorProvider);
      final settings = ref.watch(settingsStoreProvider);

      Future<(InventoryItem, PriceSnapshot, Money?)> load(
        InventoryItem item,
      ) async {
        final snapshot = await prices.snapshot(
          item.cardPrint,
          foil: item.foil,
          condition: item.condition,
        );
        final strategy = await _defaultStrategy(settings);
        return (
          item,
          snapshot,
          await prices.suggestedPrice(snapshot, strategy),
        );
      }

      return inventory.watchItem(itemId).switchMap((item) {
        if (item == null) return Stream<PriceScreenData?>.value(null);
        return prices
            .watchConditionMultipliers()
            .switchMap((_) => Stream.fromFuture(load(item)))
            .switchMap(
              (loaded) => fees.watchTable().map<PriceScreenData?>(
                (table) => PriceScreenData(
                  item: loaded.$1,
                  snapshot: loaded.$2,
                  suggested: loaded.$3,
                  fees: table,
                ),
              ),
            );
      });
    });

Future<PricingStrategy> _defaultStrategy(SettingsStore settings) async {
  final raw = await settings.getString(SettingsKeys.defaultPricingStrategy);
  return PricingStrategy.values.asNameMap()[raw] ?? PricingStrategy.market;
}
