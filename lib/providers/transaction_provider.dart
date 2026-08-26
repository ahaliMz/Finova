import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/transaction_model.dart';
import '../services/db_service.dart';

/// Holds the current user's transactions, budgets, and derived totals,
/// backed by Firebase Realtime Database.
class TransactionProvider extends ChangeNotifier {
  DbService? _db;
  StreamSubscription? _txSub;
  StreamSubscription? _budgetSub;
  StreamSubscription? _goalsSub;

  List<TransactionModel> _transactions = [];
  Map<String, double> _budgets = {};
  List<Map<String, dynamic>> _goals = [];
  bool _loading = false;
  String? _error;

  List<TransactionModel> get transactions => _transactions;
  Map<String, double> get budgets => _budgets;
  List<Map<String, dynamic>> get goals => _goals;
  bool get loading => _loading;
  String? get error => _error;

  double get totalIncome => _transactions
      .where((t) => !t.isExpense)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.isExpense)
      .fold(0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;

  /// Category -> total spent, for expenses only (used by analytics).
  Map<String, double> get expenseByCategory {
    final map = <String, double>{};
    for (final t in _transactions.where((t) => t.isExpense)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  /// Point the provider at a signed-in user (or clear on sign-out).
  void bind(String? uid) {
    _txSub?.cancel();
    _budgetSub?.cancel();
    _goalsSub?.cancel();
    if (uid == null) {
      _db = null;
      _transactions = [];
      _budgets = {};
      _goals = [];
      _loading = false;
      notifyListeners();
      return;
    }

    _db = DbService(uid);
    _loading = true;
    _error = null;
    notifyListeners();

    _txSub = _db!.watchTransactions().listen(
      (list) {
        _transactions = list;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = e.toString();
        notifyListeners();
      },
    );

    _budgetSub = _db!.watchBudgets().listen(
      (map) {
        _budgets = map;
        notifyListeners();
      },
      onError: (_) {},
    );

    _goalsSub = _db!.watchGoals().listen(
      (list) {
        _goals = list;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  // ── Transactions ──
  Future<void> add(TransactionModel tx) => _db!.addTransaction(tx);
  Future<void> update(TransactionModel tx) => _db!.updateTransaction(tx);
  Future<void> remove(String id) => _db!.deleteTransaction(id);

  // ── Budgets ──
  Future<void> setBudget(String category, double amount) =>
      _db!.setBudget(category, amount);
  Future<void> removeBudget(String category) =>
      _db!.removeBudget(category);

  // ── Savings Goals ──
  Future<void> addGoal(Map<String, dynamic> goal) => _db!.addGoal(goal);
  Future<void> updateGoalSaved(String id, double saved) =>
      _db!.updateGoalSaved(id, saved);
  Future<void> removeGoal(String id) => _db!.removeGoal(id);

  @override
  void dispose() {
    _txSub?.cancel();
    _budgetSub?.cancel();
    _goalsSub?.cancel();
    super.dispose();
  }
}
