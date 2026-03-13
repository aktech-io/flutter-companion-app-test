import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/pricing_models.dart';

class PricingService {
  final _client = DioClient.instance;

  Future<PriceResult> calculatePrice({
    required String courtId,
    required String date,
    required String startTime,
    required int durationHrs,
    int guestCount = 0,
  }) async {
    return _client.request(
      ApiEndpoints.pricingCalculate,
      method: 'POST',
      data: {
        'court_id': courtId,
        'date': date,
        'start_time': startTime,
        'duration_hrs': durationHrs,
        'guest_count': guestCount,
      },
      fromJson: (data) =>
          PriceResult.fromJson(data as Map<String, dynamic>),
    );
  }
}
