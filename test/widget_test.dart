import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';

import 'package:finova/main.dart';
import 'package:finova/models/transaction_model.dart';
import 'package:finova/pages/auth_pages.dart';
import 'package:finova/pages/budget_page.dart';
import 'package:finova/pages/dashboard_page.dart';
import 'package:finova/pages/main_shell.dart';
import 'package:finova/pages/privacy_policy_page.dart';
import 'package:finova/pages/splash_page.dart';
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
  final _profileController = StreamController<Map<String, String>>.broadcast();

  List<String> lastDeletedIds = [];
  bool clearedAllTransactions = false;
  bool clearedAllData = false;
  Map<String, String>? lastUpdatedProfile;

  void emitTransactions(List<TransactionModel> list) => _txController.add(list);

  @override
  Stream<List<TransactionModel>> watchTransactions() => _txController.stream;

  @override
  Stream<Map<String, double>> watchBudgets() => _budgetController.stream;

  @override
  Stream<List<Map<String, dynamic>>> watchGoals() => _goalsController.stream;

  @override
  Stream<Map<String, String>> watchProfile() => _profileController.stream;

  @override
  Future<void> addTransaction(TransactionModel tx) async {}

  @override
  Future<void> updateTransaction(TransactionModel tx) async {}

  @override
  Future<void> deleteTransaction(String id) async {}

  @override
  Future<void> deleteTransactionIds(List<String> ids) async {
    lastDeletedIds = ids;
  }

  @override
  Future<void> clearAllTransactions() async {
    clearedAllTransactions = true;
  }

  @override
  Future<void> clearAllData() async {
    clearedAllData = true;
  }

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

  @override
  Future<void> updateProfile(Map<String, String> profile) async {
    lastUpdatedProfile = profile;
  }

  Future<void> dispose() async {
    await _txController.close();
    await _budgetController.close();
    await _goalsController.close();
    await _profileController.close();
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

  testWidgets('LoginPage omits the removed 256-bit encrypted session card', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Secure 256-bit encrypted session'), findsNothing);
    expect(find.text('Sign In'), findsOneWidget);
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
    expect(expense.icon, Iconsax.coffee);

    final restored = TransactionModel.fromMap('tx1', expense.toMap());
    expect(restored.title, 'Lunch');
    expect(restored.amount, 350);
    expect(restored.category, 'Food');
    expect(restored.isExpense, isTrue);
    expect(restored.note, 'Cafe');
  });

  test('TransactionProvider filters monthly expenses, bulk deletes, and updates profile',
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

    await provider.removeAllByType(isExpense: true);
    expect(fakeDb.lastDeletedIds, ['1', '2']);

    await provider.removeAllByType(isExpense: false);
    expect(fakeDb.lastDeletedIds, ['3']);

    await provider.clearAllTransactions();
    expect(fakeDb.clearedAllTransactions, isTrue);

    await provider.clearAllData();
    expect(fakeDb.clearedAllData, isTrue);

    await provider.updateProfile({'name': 'Halim', 'city': 'Dhaka'});
    expect(fakeDb.lastUpdatedProfile?['city'], 'Dhaka');

    provider.dispose();
    await fakeDb.dispose();
  });

  test('FinovaFormat formats currency and signed values', () {
    expect(FinovaFormat.signed(500, true), startsWith('-৳'));
    expect(FinovaFormat.signed(500, false), startsWith('+৳'));
  });

  testWidgets('MainShell switches tabs and opens New Transaction sheet', (
    WidgetTester tester,
  ) async {
    final provider = TransactionProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>.value(
        value: provider,
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Personal Finance Overview'), findsOneWidget);

    await tester.tap(find.byIcon(Iconsax.chart_21_copy));
    await tester.pumpAndSettle();
    expect(find.text('No spending to analyze yet'), findsOneWidget);

    await tester.tap(find.byIcon(Iconsax.wallet_2_copy));
    await tester.pumpAndSettle();
    expect(find.text('No budgets set'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quick_add_button')));
    await tester.pumpAndSettle();
    expect(find.text('New Transaction'), findsOneWidget);
  });

  testWidgets('Tapping Total Income opens Income Dashboard and swipe asks confirmation', (
    WidgetTester tester,
  ) async {
    late _FakeDbService fakeDb;
    final provider = TransactionProvider(
      dbBuilder: (uid) {
        fakeDb = _FakeDbService(uid);
        return fakeDb;
      },
    );
    provider.bind('u1');

    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>.value(
        value: provider,
        child: const MaterialApp(home: DashboardPage()),
      ),
    );
    fakeDb.emitTransactions([
      TransactionModel(
        id: 'inc1',
        title: 'Freelance Pay',
        amount: 2500,
        category: 'Freelancing',
        date: DateTime(2026, 5, 15),
        isExpense: false,
      ),
    ]);
    await tester.pump();
    await tester.pumpAndSettle();

    // Scroll to transaction and swipe to verify confirmation dialog appears
    await tester.scrollUntilVisible(
      find.text('Freelance Pay'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.drag(find.text('Freelance Pay'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete Item?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Freelance Pay'), findsOneWidget);

    // Scroll back up to Total Income SummaryTile and tap to open Income Dashboard
    await tester.scrollUntilVisible(
      find.text('Total Income'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Total Income'));
    await tester.pumpAndSettle();
    expect(find.text('Income Dashboard'), findsOneWidget);
    expect(find.text('Delete All Income'), findsOneWidget);

    provider.dispose();
    await fakeDb.dispose();
  });

  testWidgets('PrivacyPolicyPage renders detailed sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: PrivacyPolicyPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your Privacy Comes First'), findsOneWidget);
    expect(find.text('1. Information We Collect'), findsOneWidget);
  });

  testWidgets('SplashPage fits small 360x600 screens without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SplashPage()));
    await tester.pumpAndSettle();

    expect(find.text('Track Smart, Save More'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('BudgetPage shows inline validation error inside Set Monthly Budget dialog', (
    WidgetTester tester,
  ) async {
    final provider = TransactionProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>.value(
        value: provider,
        child: const MaterialApp(home: BudgetPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Set First Budget'));
    await tester.pumpAndSettle();

    expect(find.text('Set Monthly Budget'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a valid positive amount.'), findsOneWidget);
  });
}
