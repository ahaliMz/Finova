import 'package:firebase_database/firebase_database.dart';

import '../models/transaction_model.dart';

/// Reads/writes transactions, budgets, savings goals, and profile info
/// under `users/{uid}/` in Firebase Realtime Database.
class DbService {
  DbService(this.uid, {FirebaseDatabase? db})
      : _txRef = (db ?? FirebaseDatabase.instance)
            .ref('users/$uid/transactions'),
        _budgetRef = (db ?? FirebaseDatabase.instance)
            .ref('users/$uid/budgets'),
        _goalsRef = (db ?? FirebaseDatabase.instance)
            .ref('users/$uid/goals'),
        _profileRef = (db ?? FirebaseDatabase.instance)
            .ref('users/$uid/profile');

  final String uid;
  final DatabaseReference _txRef;
  final DatabaseReference _budgetRef;
  final DatabaseReference _goalsRef;
  final DatabaseReference _profileRef;

  // ── Transactions ──

  /// Live stream of this user's transactions, newest first.
  Stream<List<TransactionModel>> watchTransactions() {
    return _txRef.orderByChild('date').onValue.map((event) {
      final data = event.snapshot.value;
      if (data is! Map) return <TransactionModel>[];
      final list = <TransactionModel>[];
      for (final entry in data.entries) {
        if (entry.value is! Map) continue;
        list.add(TransactionModel.fromMap(
          entry.key.toString(),
          entry.value as Map<dynamic, dynamic>,
        ));
      }
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  Future<void> addTransaction(TransactionModel tx) async {
    await _txRef.push().set(tx.toMap());
  }

  Future<void> updateTransaction(TransactionModel tx) async {
    await _txRef.child(tx.id).update(tx.toMap());
  }

  Future<void> deleteTransaction(String id) async {
    await _txRef.child(id).remove();
  }

  /// Atomically removes a batch of transactions by their IDs.
  Future<void> deleteTransactionIds(List<String> ids) async {
    if (ids.isEmpty) return;
    final updates = <String, Object?>{
      for (final id in ids) id: null,
    };
    await _txRef.update(updates);
  }

  /// Deletes all transactions for this user.
  Future<void> clearAllTransactions() async {
    await _txRef.remove();
  }

  /// Deletes all transactions, budgets, and savings goals for this user.
  Future<void> clearAllData() async {
    await Future.wait([
      _txRef.remove(),
      _budgetRef.remove(),
      _goalsRef.remove(),
    ]);
  }

  // ── Budgets ──

  /// Live stream of category budgets: { 'Food': 5000.0, 'Transport': 2000.0, … }
  Stream<Map<String, double>> watchBudgets() {
    return _budgetRef.onValue.map((event) {
      final data = event.snapshot.value;
      if (data is! Map) return <String, double>{};
      final map = <String, double>{};
      for (final entry in data.entries) {
        final val = entry.value;
        if (val is num) {
          map[entry.key.toString()] = val.toDouble();
        }
      }
      return map;
    });
  }

  /// Set budget for a category.
  Future<void> setBudget(String category, double amount) async {
    await _budgetRef.child(category).set(amount);
  }

  /// Remove budget for a category.
  Future<void> removeBudget(String category) async {
    await _budgetRef.child(category).remove();
  }

  // ── Savings Goals ──

  /// Live stream of savings goals.
  Stream<List<Map<String, dynamic>>> watchGoals() {
    return _goalsRef.onValue.map((event) {
      final data = event.snapshot.value;
      if (data is! Map) return <Map<String, dynamic>>[];
      final list = <Map<String, dynamic>>[];
      for (final entry in data.entries) {
        final val = entry.value;
        if (val is! Map) continue;
        list.add({
          'id': entry.key.toString(),
          'name': (val['name'] ?? '').toString(),
          'target': (val['target'] as num?)?.toDouble() ?? 0.0,
          'saved': (val['saved'] as num?)?.toDouble() ?? 0.0,
          'icon': (val['icon'] ?? 'savings').toString(),
        });
      }
      return list;
    });
  }

  Future<void> addGoal(Map<String, dynamic> goal) async {
    await _goalsRef.push().set(goal);
  }

  Future<void> updateGoalSaved(String id, double saved) async {
    await _goalsRef.child(id).update({'saved': saved});
  }

  Future<void> removeGoal(String id) async {
    await _goalsRef.child(id).remove();
  }

  // ── Profile ──

  /// Live stream of optional extended profile fields.
  Stream<Map<String, String>> watchProfile() {
    return _profileRef.onValue.map((event) {
      final data = event.snapshot.value;
      if (data is! Map) return <String, String>{};
      return {
        for (final entry in data.entries)
          if (entry.value != null) entry.key.toString(): entry.value.toString(),
      };
    });
  }

  Future<void> updateProfile(Map<String, String> profile) async {
    await _profileRef.update(profile);
  }
}
