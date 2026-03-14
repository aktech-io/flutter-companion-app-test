import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/coaches_service.dart';
import '../../domain/models/coach_models.dart';

final coachesServiceProvider = Provider((ref) => CoachesService());

final coachesListProvider =
    FutureProvider.autoDispose<List<Coach>>((ref) async {
  final service = ref.read(coachesServiceProvider);
  return service.listCoaches();
});

final coachDetailProvider =
    FutureProvider.autoDispose.family<Coach, String>((ref, id) async {
  final service = ref.read(coachesServiceProvider);
  return service.getCoach(id);
});

final coachScheduleProvider = FutureProvider.autoDispose
    .family<List<CoachAvailability>, String>((ref, id) async {
  final service = ref.read(coachesServiceProvider);
  return service.getCoachSchedule(id);
});

final pendingSessionsProvider =
    FutureProvider.autoDispose<List<CoachSession>>((ref) async {
  final service = ref.read(coachesServiceProvider);
  return service.getPendingSessions();
});
