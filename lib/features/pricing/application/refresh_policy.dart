import 'package:meta/meta.dart';

/// Quando riscaricare il price guide Cardmarket.
///
/// Cardmarket rigenera `price_guide_1.json` una volta al giorno (di notte,
/// ora di Berlino): si scarica **al massimo una volta ogni [minInterval]**
/// dall'ultimo aggiornamento riuscito. Dopo un tentativo fallito si
/// riprova solo dopo [retryAfterFailure], per non insistere senza rete.
/// `force` ignora entrambi i limiti.
@immutable
class PriceGuideRefreshPolicy {
  const PriceGuideRefreshPolicy({
    this.minInterval = const Duration(hours: 24),
    this.retryAfterFailure = const Duration(hours: 1),
  });

  final Duration minInterval;
  final Duration retryAfterFailure;

  bool shouldRefresh({
    required DateTime now,
    required DateTime? lastSuccess,
    required DateTime? lastAttempt,
    bool force = false,
  }) {
    if (force) return true;
    final failedAfterSuccess =
        lastAttempt != null &&
        (lastSuccess == null || lastAttempt.isAfter(lastSuccess));
    if (failedAfterSuccess &&
        now.difference(lastAttempt).abs() < retryAfterFailure) {
      return false;
    }
    if (lastSuccess == null) return true;
    // Orologio spostato indietro: meglio riscaricare che restare fermi.
    if (lastSuccess.isAfter(now)) return true;
    return now.difference(lastSuccess) >= minInterval;
  }
}
