import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/slots_service.dart';
import '../../domain/models/slot_models.dart';

final slotsServiceProvider = Provider((ref) => SlotsService());

/// Fetches availability for a given date. Invalidate to refetch.
final availabilityProvider =
    FutureProvider.family<AvailabilityGrid, String>((ref, date) async {
  final service = ref.read(slotsServiceProvider);
  return service.getAvailability(date: date);
});
