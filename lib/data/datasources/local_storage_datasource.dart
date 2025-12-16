import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';
import '../models/spending_limit_model.dart';

class LocalStorageDatasource {
  final SharedPreferences prefs;

  LocalStorageDatasource(this.prefs);

  static const String _balanceKey = 'balance';
  static const String _transactionsKey = 'transactions';
  static const String _spendingLimitsKey = 'spending_limits';

  Future<double> getBalance() async {
    return prefs.getDouble(_balanceKey) ?? 10000.0;
  }

  Future<void> saveBalance(double balance) async {
    await prefs.setDouble(_balanceKey, balance);
  }

  Future<List<TransactionModel>> getTransactions() async {
    final String? jsonString = prefs.getString(_transactionsKey);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => TransactionModel.fromJson(json)).toList();
  }

  Future<void> saveTransactions(List<TransactionModel> transactions) async {
    final jsonList = transactions.map((t) => t.toJson()).toList();
    await prefs.setString(_transactionsKey, json.encode(jsonList));
  }

  Future<List<SpendingLimitModel>> getSpendingLimits() async {
    final String? jsonString = prefs.getString(_spendingLimitsKey);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => SpendingLimitModel.fromJson(json)).toList();
  }

  Future<void> saveSpendingLimits(List<SpendingLimitModel> limits) async {
    final jsonList = limits.map((l) => l.toJson()).toList();
    await prefs.setString(_spendingLimitsKey, json.encode(jsonList));
  }
}