import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/dashboard_models.dart';

class DashboardService {
  final _client = DioClient.instance;

  Future<DashboardKpis> getKpis() async {
    return _client.request(
      ApiEndpoints.dashboardKpis,
      fromJson: (data) =>
          DashboardKpis.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<RevenueChart> getRevenueChart({int days = 7}) async {
    return _client.request(
      ApiEndpoints.dashboardRevenueChart,
      queryParameters: {'days': days},
      fromJson: (data) =>
          RevenueChart.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<List<RecentBooking>> getRecentBookings({int limit = 5}) async {
    return _client.request(
      ApiEndpoints.dashboardRecentBookings,
      queryParameters: {'limit': limit},
      fromJson: (data) => (data as List)
          .map((e) => RecentBooking.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<DashboardAlerts> getAlerts() async {
    return _client.request(
      ApiEndpoints.dashboardAlerts,
      fromJson: (data) =>
          DashboardAlerts.fromJson(data as Map<String, dynamic>),
    );
  }
}
