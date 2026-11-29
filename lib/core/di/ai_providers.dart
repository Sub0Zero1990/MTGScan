// OWNER: WP-G (IA / OpenRouter).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/contracts.dart';
import '../fakes/fakes.dart';

final aiConnectionServiceProvider = Provider<AiConnectionService>(
  (ref) => FakeAiConnectionService(),
);

final aiDeckAdvisorProvider = Provider<AiDeckAdvisor>(
  (ref) => FakeAiDeckAdvisor(),
);
