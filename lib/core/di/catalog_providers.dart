// OWNER: WP-A (catalogo). Unico file da modificare per collegare
// l'implementazione reale: sostituire il fake mantenendo nome e tipo.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/contracts.dart';
import '../fakes/fakes.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => FakeCatalogRepository(),
);
