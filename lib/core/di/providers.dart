/// Registro dei provider di dependency injection.
///
/// Ogni file `*_providers.dart` appartiene a un solo work package (vedi
/// l'intestazione `OWNER`): per passare dal fake all'implementazione reale
/// si modifica **solo** quel file, mantenendo nome e tipo del provider.
library;

export 'ai_providers.dart';
export 'app_providers.dart';
export 'catalog_providers.dart';
export 'core_providers.dart';
export 'deck_providers.dart';
export 'inventory_providers.dart';
export 'marketplace_providers.dart';
export 'pricing_providers.dart';
export 'scanner_providers.dart';
export 'todo_providers.dart';
