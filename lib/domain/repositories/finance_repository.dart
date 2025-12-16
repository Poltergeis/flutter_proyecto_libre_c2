import '../entities/transaction.dart';
import '../entities/spending_limit.dart';

abstract class FinanceRepository {
  Future<double> getBalance();
  Future<void> updateBalance(double newBalance);
  Future<List<Transaction>> getTransactions();
  Future<void> addTransaction(Transaction transaction);
  Future<List<SpendingLimit>> getSpendingLimits();
  Future<void> addSpendingLimit(SpendingLimit limit);
  Future<void> updateSpendingLimit(SpendingLimit limit);
  Future<void> deleteSpendingLimit(String id);
}