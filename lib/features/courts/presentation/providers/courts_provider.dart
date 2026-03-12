import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/courts_service.dart';
import '../../domain/models/court_models.dart';

final courtsServiceProvider = Provider((ref) => CourtsService());

final courtsProvider =
    FutureProvider.autoDispose<List<CourtResponse>>((ref) async {
  final service = ref.read(courtsServiceProvider);
  return service.listCourts();
});

final courtProvider =
    FutureProvider.autoDispose.family<CourtResponse, String>((ref, id) async {
  final service = ref.read(courtsServiceProvider);
  return service.getCourt(id);
});
