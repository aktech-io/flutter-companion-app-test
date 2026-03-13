import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/pricing_service.dart';

final pricingServiceProvider = Provider((ref) => PricingService());
