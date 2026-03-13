import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/payment_models.dart';

class PaymentsService {
  final _client = DioClient.instance;

  /// List member's own transactions (paginated).
  Future<ApiSuccess<List<TransactionResponse>>> listMyTransactions({
    int page = 1,
    int limit = 20,
  }) async {
    return _client.requestPaginated(
      ApiEndpoints.myTransactions,
      queryParameters: {'page': page, 'page_size': limit},
      fromJson: (data) => (data as List)
          .map((e) => TransactionResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// List all payments for admin (paginated, filterable).
  Future<ApiSuccess<List<AdminPaymentResponse>>> listAdminPayments({
    String? status,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final params = <String, dynamic>{'page': page, 'page_size': limit};
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (search != null && search.isNotEmpty) params['search'] = search;

    return _client.requestPaginated(
      ApiEndpoints.adminPayments,
      queryParameters: params,
      fromJson: (data) => (data as List)
          .map((e) =>
              AdminPaymentResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Get daily payment summary for admin.
  Future<DailySummaryResponse> getDailySummary({String? date}) async {
    final params = <String, dynamic>{};
    if (date != null) params['date'] = date;

    return _client.request(
      ApiEndpoints.adminPaymentsDailySummary,
      queryParameters: params,
      fromJson: (data) =>
          DailySummaryResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Initiate a refund for a payment (admin only).
  Future<void> initiateRefund(String paymentId, String reason) async {
    await _client.request<dynamic>(
      ApiEndpoints.adminPaymentRefund(paymentId),
      method: 'POST',
      data: {'reason': reason},
    );
  }

  /// Check payment status.
  Future<PaymentResponse> getPaymentStatus(String paymentId) async {
    return _client.request(
      ApiEndpoints.paymentStatus(paymentId),
      fromJson: (data) =>
          PaymentResponse.fromJson(data as Map<String, dynamic>),
    );
  }
}
