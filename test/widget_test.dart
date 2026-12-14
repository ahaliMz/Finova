import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finova/main.dart';
import 'package:finova/models/transaction_model.dart';
import 'package:finova/providers/transaction_provider.dart';
import 'package:finova/services/db_service.dart';
import 'package:finova/src/finova_shared.dart';

class _FakeDbService implements DbService {
  _FakeDbService(this.uid);

  @override
  final String uid;

  final _txController = StreamController<List<TransactionModel>>.broadcast();
  final _budgetController = StreamController<Map<String, double>>.broadcast();
  final _goalsController =
      StreamController<List<Map<String, dynamic>>>.broadcast();

  void emitTransactions(List<TransactionModel> list) => _txController.add(list);

  @override
  Stream<List<TransactionModel>> watchTransactions() => _txController.stream;

  @override
  Stream<Map<String, double>> watchBudgets() => _budgetController.stream;

  @override
  Stream<List<Map<String, dynamic>>> watchGoals() => _goalsController.stream;

  @override
  Future<void> addTransaction(TransactionModel tx) async {}

  @override
  Future<void> updateTransaction(TransactionModel tx) async {}

  @override
  Future<void> deleteTransaction(String id) async {}

  @override
  Future<void> setBudget(String category, double amount) async {}

  @override
  Future<void> removeBudget(String category) async {}

  @override
  Future<void> addGoal(Map<String, dynamic> goal) async {}

  @override
  Future<void> updateGoalSaved(String id, double saved) async {}

  @override
  Future<void> removeGoal(String id) async {}

  Future<void> dispose() async {
    await _txController.close();
    await _budgetController.close();
    await _goalsController.close();
  }
}

void main() {
  testWidgets('renders the Finova splash page when signed out', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      FinovaApp(
        authStateStream: Stream<User?>.value(null),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Finova'), findsWidgets);
    expect(find.text('Track Smart, Save More'), findsOneWidget);
  });

  test('TransactionModel serializes and computes signedAmount', () {
    final date = DateTime(2026, 5, 10);
    final expense = TransactionModel(
      id: 'tx1',
      title: 'Lunch',
      amount: 350,
      category: 'Food',
      date: date,
      isExpense: true,
      note: 'Cafe',
    );
    expect(expense.signedAmount, -350);
    expect(expense.icon, Icons.restaurant_rounded);

    final restored = TransactionModel.fromMap('tx1', expense.toMap());
    expect(restored.title, 'Lunch');
    expect(restored.amount, 350);
    expect(restored.category, 'Food');
    expect(restored.isExpense, isTrue);
    expect(restored.note, 'Cafe');
  });

  test('TransactionProvider filters monthly expenses and guards unbound writes',
      () async {
    late _FakeDbService fakeDb;
    final provider = TransactionProvider(
      dbBuilder: (uid) {
        fakeDb = _FakeDbService(uid);
        return fakeDb;
      },
    );

    expect(
      () => provider.add(
        TransactionModel(
          id: '',
          title: 'Test',
          amount: 100,
          category: 'Food',
          date: DateTime(2026, 5, 1),
          isExpense: true,
        ),
      ),
      throwsStateError,
    );

    provider.bind('user-1');
    // Re-binding the same uid should be a no-op and keep loading state intact.
    provider.bind('user-1');

    fakeDb.emitTransactions([
      TransactionModel(
        id: '1',
        title: 'May Groceries',
        amount: 1200,
        category: 'Food',
        date: DateTime(2026, 5, 12),
        isExpense: true,
      ),
      TransactionModel(
        id: '2',
        title: 'April Groceries',
        amount: 800,
        category: 'Food',
        date: DateTime(2026, 4, 20),
        isExpense: true,
      ),
      TransactionModel(
        id: '3',
        title: 'May Salary',
        amount: 5000,
        category: 'Salary',
        date: DateTime(2026, 5, 1),
        isExpense: false,
      ),
    ]);

    await Future<void>.delayed(Duration.zero);

    expect(provider.totalIncome, 5000);
    expect(provider.totalExpense, 2000);
    expect(provider.balance, 3000);

    final mayExpenses = provider.expenseByCategoryForMonth(DateTime(2026, 5));
    expect(mayExpenses['Food'], 1200);

    provider.dispose();
    await fakeDb.dispose();
  });

  test('FinovaFormat formats currency and signed values', () {
    expect(FinovaFormat.signed(500, true), startsWith('-৳'));
    expect(FinovaFormat.signed(500, false), startsWith('+৳'));
  });
}
