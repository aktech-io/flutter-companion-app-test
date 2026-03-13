import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/report_models.dart';

class ReportsService {
  final _client = DioClient.instance;

  Future<RevenueReportResponse> getRevenueReport({
    String period = 'monthly',
  }) async {
    final params = <String, dynamic>{'period': period};

    return _client.request(
      ApiEndpoints.reportsRevenue,
      queryParameters: params,
      fromJson: (data) =>
          RevenueReportResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<BookingStatsResponse> getBookingStats({
    String period = 'monthly',
  }) async {
    final params = <String, dynamic>{'period': period};

    return _client.request(
      ApiEndpoints.reportsBookings,
      queryParameters: params,
      fromJson: (data) =>
          BookingStatsResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<MemberGrowthResponse> getMemberGrowth() async {
    return _client.request(
      ApiEndpoints.reportsMembers,
      fromJson: (data) =>
          MemberGrowthResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<CourtUtilizationResponse> getCourtUtilization() async {
    return _client.request(
      ApiEndpoints.reportsCourts,
      fromJson: (data) =>
          CourtUtilizationResponse.fromJson(data as Map<String, dynamic>),
    );
  }
}
