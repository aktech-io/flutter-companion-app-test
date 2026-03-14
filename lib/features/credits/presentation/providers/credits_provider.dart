import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/credit_models.dart';
import '../../data/credits_service.dart';

final creditsServiceProvider = Provider((ref) => CreditsService());

final creditBalanceProvider = FutureProvider.autoDispose<CreditBalanceResponse>((ref) async {
  final service = ref.read(creditsServiceProvider);
  return service.getCreditBalance();
});

final creditTransactionsProvider =
    FutureProvider.autoDispose<List<CreditTransaction>>((ref) async {
  final service = ref.read(creditsServiceProvider);
  final result = await service.listTransactions();
  return result.data;
});
