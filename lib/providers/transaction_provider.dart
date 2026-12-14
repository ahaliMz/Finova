import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/transaction_model.dart';
import '../services/db_service.dart';

/// Holds the current user's transactions, budgets, and derived totals,
/// backed by Firebase Realtime Database.
class TransactionProvider extends ChangeNotifier {
  TransactionProvider({DbService Function(String uid)? dbBuilder})
      : _dbBuilder = dbBuilder ?? DbService.new;

  final DbService Function(String uid) _dbBuilder;
  DbService? _db;
  String? _boundUid;
  bool _isBound = false;
  StreamSubscription? _txSub;
  StreamSubscription? _budgetSub;
  StreamSubscription? _goalsSub;
  StreamSubscription? _profileSub;

  List<TransactionModel> _transactions = [];
  Map<String, double> _budgets = {};
  List<Map<String, dynamic>> _goals = [];
  Map<String, String> _profile = {};
  bool _loading = false;
  String? _error;

  List<TransactionModel> get transactions => _transactions;
  Map<String, double> get budgets => _budgets;
  List<Map<String, dynamic>> get goals => _goals;
  Map<String, String> get profile => _profile;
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

  /// Category -> total spent for a specific month (used by monthly budgets).
  Map<String, double> expenseByCategoryForMonth(DateTime month) {
    final map = <String, double>{};
    for (final t in _transactions) {
      if (t.isExpense && t.date.year == month.year && t.date.month == month.month) {
        map[t.category] = (map[t.category] ?? 0) + t.amount;
      }
    }
    return map;
  }

  /// Point the provider at a signed-in user (or clear on sign-out).
  void bind(String? uid) {
    if (_isBound && _boundUid == uid) return;
    _isBound = true;
    _boundUid = uid;

    _txSub?.cancel();
    _budgetSub?.cancel();
    _goalsSub?.cancel();
    _profileSub?.cancel();
    if (uid == null) {
      _db = null;
      _transactions = [];
      _budgets = {};
      _goals = [];
      _profile = {};
      _loading = false;
      _error = null;
      notifyListeners();
      return;
    }

    _db = _dbBuilder(uid);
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
      onError: (Object e) {
        _error = e.toString();
        notifyListeners();
      },
    );

    _goalsSub = _db!.watchGoals().listen(
      (list) {
        _goals = list;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e.toString();
        notifyListeners();
      },
    );

    _profileSub = _db!.watchProfile().listen(
      (map) {
        _profile = map;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  DbService _requireDb() {
    final db = _db;
    if (db == null) {
      throw StateError('No signed-in user bound to TransactionProvider.');
    }
    return db;
  }

  // ── Transactions ──
  Future<void> add(TransactionModel tx) => _requireDb().addTransaction(tx);
  Future<void> update(TransactionModel tx) => _requireDb().updateTransaction(tx);
  Future<void> remove(String id) => _requireDb().deleteTransaction(id);

  Future<void> removeAllByType({required bool isExpense}) async {
    final db = _requireDb();
    final ids = _transactions
        .where((t) => t.isExpense == isExpense)
        .map((t) => t.id)
        .toList();
    await db.deleteTransactionIds(ids);
  }

  Future<void> clearAllTransactions() => _requireDb().clearAllTransactions();
  Future<void> clearAllData() => _requireDb().clearAllData();

  // ── Profile ──
  Future<void> updateProfile(Map<String, String> data) =>
      _requireDb().updateProfile(data);

  // ── Budgets ──
  Future<void> setBudget(String category, double amount) =>
      _requireDb().setBudget(category, amount);
  Future<void> removeBudget(String category) =>
      _requireDb().removeBudget(category);

  // ── Savings Goals ──
  Future<void> addGoal(Map<String, dynamic> goal) => _requireDb().addGoal(goal);
  Future<void> updateGoalSaved(String id, double saved) =>
      _requireDb().updateGoalSaved(id, saved);
  Future<void> removeGoal(String id) => _requireDb().removeGoal(id);

  @override
  void dispose() {
    _txSub?.cancel();
    _budgetSub?.cancel();
    _goalsSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
