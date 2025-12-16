import 'package:flutter/material.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/spending_limit.dart';
import '../../domain/repositories/finance_repository.dart';

class FinanceProvider extends ChangeNotifier {
  final FinanceRepository repository;

  FinanceProvider(this.repository);

  double _balance = 0.0;
  List<Transaction> _transactions = [];
  List<SpendingLimit> _spendingLimits = [];
  bool _isLoading = false;

  double get balance => _balance;
  List<Transaction> get transactions => _transactions;
  List<SpendingLimit> get spendingLimits => _spendingLimits;
  bool get isLoading => _isLoading;

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    _balance = await repository.getBalance();
    _transactions = await repository.getTransactions();
    _spendingLimits = await repository.getSpendingLimits();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> processTransaction(String description, double amount, TransactionType type) async {
    if (amount <= 0) return false;
    if (type != TransactionType.income && amount > _balance) return false;

    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      description: description,
      amount: amount,
      date: DateTime.now(),
      type: type,
    );

    if (type == TransactionType.income) {
      _balance += amount;
    } else {
      _balance -= amount;
      
      if (type == TransactionType.service || type == TransactionType.expense) {
        await _updateSpendingLimits(description, amount);
      }
    }

    await repository.updateBalance(_balance);
    await repository.addTransaction(transaction);
    _transactions.insert(0, transaction);

    notifyListeners();
    return true;
  }

  Future<void> _updateSpendingLimits(String category, double amount) async {
    for (var limit in _spendingLimits) {
      if (limit.category.toLowerCase() == category.toLowerCase()) {
        final updatedLimit = SpendingLimit(
          id: limit.id,
          category: limit.category,
          limit: limit.limit,
          spent: limit.spent + amount,
        );
        await repository.updateSpendingLimit(updatedLimit);
        final index = _spendingLimits.indexWhere((l) => l.id == limit.id);
        if (index != -1) {
          _spendingLimits[index] = updatedLimit;
        }
        break;
      }
    }
  }

  Future<bool> addSpendingLimit(String category, double limit) async {
    if (category.isEmpty || limit <= 0) return false;

    final newLimit = SpendingLimit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      category: category,
      limit: limit,
      spent: 0.0,
    );

    await repository.addSpendingLimit(newLimit);
    _spendingLimits.add(newLimit);
    notifyListeners();
    return true;
  }

  Future<void> deleteSpendingLimit(String id) async {
    await repository.deleteSpendingLimit(id);
    _spendingLimits.removeWhere((l) => l.id == id);
    notifyListeners();
  }
}