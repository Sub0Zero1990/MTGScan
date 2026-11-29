import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Tipo di connessione, quanto basta per decidere se scaricare file grandi.
enum NetworkKind {
  /// Nessuna rete.
  none,

  /// Wi-Fi o Ethernet: si scarica in automatico.
  unmetered,

  /// Rete mobile (o tipo non riconosciuto, es. solo VPN): si scarica in
  /// automatico solo se l'utente lo consente.
  metered,
}

/// Stato della rete del dispositivo (override nei test).
abstract interface class NetworkStatus {
  Future<NetworkKind> current();

  /// Emette a ogni cambio di connessione (non emette il valore iniziale).
  Stream<NetworkKind> changes();
}

/// [NetworkStatus] reale su `connectivity_plus`.
class ConnectivityNetworkStatus implements NetworkStatus {
  ConnectivityNetworkStatus([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  static NetworkKind kindOf(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet)) {
      return NetworkKind.unmetered;
    }
    if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
      return NetworkKind.none;
    }
    return NetworkKind.metered;
  }

  @override
  Future<NetworkKind> current() async =>
      kindOf(await _connectivity.checkConnectivity());

  @override
  Stream<NetworkKind> changes() =>
      _connectivity.onConnectivityChanged.map(kindOf).distinct();
}

/// [NetworkStatus] fisso o pilotato a mano (test, ambienti senza plugin).
class FixedNetworkStatus implements NetworkStatus {
  FixedNetworkStatus([this._kind = NetworkKind.unmetered]);

  NetworkKind _kind;
  final StreamController<NetworkKind> _changes =
      StreamController<NetworkKind>.broadcast(sync: true);

  NetworkKind get kind => _kind;

  set kind(NetworkKind value) {
    if (value == _kind) return;
    _kind = value;
    _changes.add(value);
  }

  @override
  Future<NetworkKind> current() async => _kind;

  @override
  Stream<NetworkKind> changes() => _changes.stream;
}
