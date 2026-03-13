import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/reports_service.dart';
import '../../domain/models/report_models.dart';

final reportsServiceProvider = Provider((ref) => ReportsService());

/// Selected period for revenue & booking reports.
final reportsPeriodProvider = StateProvider<String>((ref) => 'monthly');

final revenueReportProvider =
    FutureProvider.autoDispose<RevenueReportResponse>((ref) async {
  final service = ref.read(reportsServiceProvider);
  final period = ref.watch(reportsPeriodProvider);
  return service.getRevenueReport(period: period);
});

final bookingStatsProvider =
    FutureProvider.autoDispose<BookingStatsResponse>((ref) async {
  final service = ref.read(reportsServiceProvider);
  final period = ref.watch(reportsPeriodProvider);
  return service.getBookingStats(period: period);
});

final memberGrowthProvider =
    FutureProvider.autoDispose<MemberGrowthResponse>((ref) async {
  final service = ref.read(reportsServiceProvider);
  return service.getMemberGrowth();
});

final courtUtilizationProvider =
    FutureProvider.autoDispose<CourtUtilizationResponse>((ref) async {
  final service = ref.read(reportsServiceProvider);
  return service.getCourtUtilization();
});
