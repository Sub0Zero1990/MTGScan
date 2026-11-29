/// Stato del permesso fotocamera, indipendente da `permission_handler`.
enum CameraPermissionStatus {
  granted,

  /// Non ancora concesso: si può chiedere.
  denied,

  /// Negato in modo permanente (Android "non chiedere più", iOS negato):
  /// solo dalle impostazioni di sistema.
  permanentlyDenied,

  /// Bloccato da policy (controllo parentale, MDM).
  restricted,
}

/// Permesso fotocamera (implementazione reale: `PermissionHandlerCamera
/// Permission` in `data/`; nei test un fake).
abstract interface class CameraPermissionService {
  Future<CameraPermissionStatus> status();

  /// Mostra la richiesta di sistema (se possibile) e restituisce l'esito.
  Future<CameraPermissionStatus> request();

  /// Apre le impostazioni dell'app; `false` se non è stato possibile.
  Future<bool> openSettings();
}
