import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import 'credit_models.dart';

class CreditsService {
  final _client = DioClient.instance;

  Future<CreditBalanceResponse> getCreditBalance() async {
    return _client.request(
      ApiEndpoints.myCredits,
      fromJson: (data) =>
          CreditBalanceResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiSuccess<List<CreditTransaction>>> listTransactions({
    int page = 1,
    int perPage = 20,
  }) async {
    return _client.requestPaginated(
      ApiEndpoints.myCreditTransactions,
      queryParameters: {'page': page, 'per_page': perPage},
      fromJson: (data) => (data as List)
          .map((e) => CreditTransaction.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
