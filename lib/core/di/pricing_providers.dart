// OWNER: WP-D (prezzi e commissioni).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/contracts.dart';
import '../fakes/fakes.dart';
import 'core_providers.dart';

final priceServiceProvider = Provider<PriceService>(
  (ref) => FakePriceService(clock: ref.watch(clockProvider)),
);

final feeCalculatorProvider = Provider<FeeCalculator>(
  (ref) => FakeFeeCalculator(),
);
