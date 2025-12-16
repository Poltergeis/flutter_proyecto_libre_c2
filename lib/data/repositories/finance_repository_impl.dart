import '../../domain/entities/transaction.dart';
import '../../domain/entities/spending_limit.dart';
import '../../domain/repositories/finance_repository.dart';
import '../datasources/local_storage_datasource.dart';
import '../models/transaction_model.dart';
import '../models/spending_limit_model.dart';

class FinanceRepositoryImpl implements FinanceRepository {
  final LocalStorageDatasource datasource;

  FinanceRepositoryImpl(this.datasource);

  @override
  Future<double> getBalance() async {
    return await datasource.getBalance();
  }

  @override
  Future<void> updateBalance(double newBalance) async {
    await datasource.saveBalance(newBalance);
  }

  @override
  Future<List<Transaction>> getTransactions() async {
    return await datasource.getTransactions();
  }

  @override
  Future<void> addTransaction(Transaction transaction) async {
    final transactions = await datasource.getTransactions();
    transactions.insert(0, TransactionModel.fromEntity(transaction));
    await datasource.saveTransactions(transactions);
  }

  @override
  Future<List<SpendingLimit>> getSpendingLimits() async {
    return await datasource.getSpendingLimits();
  }

  @override
  Future<void> addSpendingLimit(SpendingLimit limit) async {
    final limits = await datasource.getSpendingLimits();
    limits.add(SpendingLimitModel.fromEntity(limit));
    await datasource.saveSpendingLimits(limits);
  }

  @override
  Future<void> updateSpendingLimit(SpendingLimit limit) async {
    final limits = await datasource.getSpendingLimits();
    final index = limits.indexWhere((l) => l.id == limit.id);
    if (index != -1) {
      limits[index] = SpendingLimitModel.fromEntity(limit);
      await datasource.saveSpendingLimits(limits);
    }
  }

  @override
  Future<void> deleteSpendingLimit(String id) async {
    final limits = await datasource.getSpendingLimits();
    limits.removeWhere((l) => l.id == id);
    await datasource.saveSpendingLimits(limits);
  }
}