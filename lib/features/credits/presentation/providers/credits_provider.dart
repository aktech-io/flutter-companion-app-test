import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/credit_models.dart';
import '../../data/credits_service.dart';

final creditsServiceProvider = Provider((ref) => CreditsService());

final walletBalanceProvider = FutureProvider.autoDispose<WalletResponse>((ref) async {
  final service = ref.read(creditsServiceProvider);
  return service.getBalance();
});

final creditTransactionsProvider =
    FutureProvider.autoDispose<List<CreditTransaction>>((ref) async {
  final service = ref.read(creditsServiceProvider);
  final result = await service.listTransactions();
  return result.data;
});
