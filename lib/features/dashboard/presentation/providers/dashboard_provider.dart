import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/dashboard_service.dart';
import '../../domain/models/dashboard_models.dart';

final dashboardServiceProvider = Provider((ref) => DashboardService());

final dashboardKpisProvider =
    FutureProvider.autoDispose<DashboardKpis>((ref) async {
  final service = ref.read(dashboardServiceProvider);
  return service.getKpis();
});

final revenueChartProvider =
    FutureProvider.autoDispose<RevenueChart>((ref) async {
  final service = ref.read(dashboardServiceProvider);
  return service.getRevenueChart();
});

final recentBookingsProvider =
    FutureProvider.autoDispose<List<RecentBooking>>((ref) async {
  final service = ref.read(dashboardServiceProvider);
  return service.getRecentBookings();
});

final dashboardAlertsProvider =
    FutureProvider.autoDispose<DashboardAlerts>((ref) async {
  final service = ref.read(dashboardServiceProvider);
  return service.getAlerts();
});
