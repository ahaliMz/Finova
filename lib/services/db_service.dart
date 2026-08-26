import 'package:firebase_database/firebase_database.dart';

import '../models/transaction_model.dart';

/// Reads/writes transactions, budgets, and savings goals
/// under `users/{uid}/` in Firebase Realtime Database.
class DbService {
  DbService(this.uid, {FirebaseDatabase? db})
      : _txRef = (db ?? FirebaseDatabase.instance)
            .ref('users/$uid/transactions'),
        _budgetRef = (db ?? FirebaseDatabase.instance)
            .ref('users/$uid/budgets'),
        _goalsRef = (db ?? FirebaseDatabase.instance)
            .ref('users/$uid/goals');

  final String uid;
  final DatabaseReference _txRef;
  final DatabaseReference _budgetRef;
  final DatabaseReference _goalsRef;

  // ── Transactions ──

  /// Live stream of this user's transactions, newest first.
  Stream<List<TransactionModel>> watchTransactions() {
    return _txRef.orderByChild('date').onValue.map((event) {
      final data = event.snapshot.value;
      if (data is! Map) return <TransactionModel>[];
      final list = data.entries
          .map((e) => TransactionModel.fromMap(
                e.key.toString(),
                e.value as Map<dynamic, dynamic>,
              ))
          .toList();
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

  // ── Budgets ──

  /// Live stream of category budgets: { 'Food': 5000.0, 'Transport': 2000.0, … }
  Stream<Map<String, double>> watchBudgets() {
    return _budgetRef.onValue.map((event) {
      final data = event.snapshot.value;
      if (data is! Map) return <String, double>{};
      return data.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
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
      return data.entries.map((e) {
        final val = e.value as Map<dynamic, dynamic>;
        return {
          'id': e.key.toString(),
          'name': val['name'] ?? '',
          'target': (val['target'] as num?)?.toDouble() ?? 0,
          'saved': (val['saved'] as num?)?.toDouble() ?? 0,
          'icon': val['icon'] ?? 'savings',
        };
      }).toList();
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
}
