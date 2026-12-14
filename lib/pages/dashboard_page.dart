import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../services/auth_service.dart';
import '../src/finova_shared.dart';
import 'add_expense_page.dart';
import 'add_income_page.dart';
import 'analytics_page.dart';
import 'budget_page.dart';
import 'report_page.dart';
import 'savings_goals_page.dart';
import 'transaction_detail_page.dart';
import 'transactions_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return Scaffold(
      backgroundColor: FinovaColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset('finova.png', width: 40, height: 40, fit: BoxFit.contain),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Finova', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                Text('Home Dashboard', style: TextStyle(fontSize: 14, color: FinovaColors.muted)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new_rounded),
            tooltip: 'Sign out',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sign Out?', style: TextStyle(fontWeight: FontWeight.w800)),
                  content: const Text('You will need to log in again.'),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Sign Out', style: TextStyle(color: FinovaColors.danger)),
                    ),
                  ],
                ),
              );
              if (confirm == true) await AuthService().signOut();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: FinovaColors.emerald,
        foregroundColor: Colors.white,
        onPressed: () => openPage(context, const AddExpensePage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: provider.loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
                children: [
                  if (provider.error != null) ...[
                    ErrorBanner(message: provider.error!),
                    const SizedBox(height: 14),
                  ],
                  BalanceCard(
                    balance: provider.balance,
                    income: provider.totalIncome,
                    expense: provider.totalExpense,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: QuickAction(title: 'Add Income', icon: Icons.add_circle_outline_rounded, onTap: () => openPage(context, const AddIncomePage()))),
                      const SizedBox(width: 12),
                      Expanded(child: QuickAction(title: 'Add Expense', icon: Icons.remove_circle_outline_rounded, onTap: () => openPage(context, const AddExpensePage()))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: QuickAction(title: 'Analytics', icon: Icons.bar_chart_rounded, onTap: () => openPage(context, const AnalyticsPage()))),
                      const SizedBox(width: 12),
                      Expanded(child: QuickAction(title: 'Budgets', icon: Icons.account_balance_wallet_outlined, onTap: () => openPage(context, const BudgetPage()))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: QuickAction(title: 'Reports', icon: Icons.picture_as_pdf_rounded, onTap: () => openPage(context, const ReportPage()))),
                      const SizedBox(width: 12),
                      Expanded(child: QuickAction(title: 'Goals', icon: Icons.savings_rounded, onTap: () => openPage(context, const SavingsGoalsPage()))),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(child: SummaryTile(title: 'Income', value: FinovaFormat.money(provider.totalIncome), accent: FinovaColors.emerald)),
                      const SizedBox(width: 12),
                      Expanded(child: SummaryTile(title: 'Expense', value: FinovaFormat.money(provider.totalExpense), accent: FinovaColors.danger)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SectionTitle(
                    title: 'Recent Transactions',
                    action: provider.transactions.isNotEmpty ? 'See All' : '',
                    onActionTap: () => openPage(context, const TransactionsPage()),
                  ),
                  const SizedBox(height: 10),
                  if (provider.transactions.isEmpty)
                    const _EmptyTransactions()
                  else
                    ...provider.transactions.take(15).map(
                          (t) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: DismissibleTransaction(
                              transaction: t,
                              onDelete: () => context.read<TransactionProvider>().remove(t.id),
                            ),
                          ),
                        ),
                  const SizedBox(height: 18),
                  const _FinancialTipCard(),
                ],
              ),
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 48, color: FinovaColors.muted),
          SizedBox(height: 12),
          Text('No transactions yet', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
          SizedBox(height: 6),
          Text('Tap "Add Income" or "Add Expense" to record your first transaction.', textAlign: TextAlign.center, style: TextStyle(color: FinovaColors.muted, height: 1.4)),
        ],
      ),
    );
  }
}

/// A transaction row that can be swiped away to delete.
class DismissibleTransaction extends StatelessWidget {
  const DismissibleTransaction({super.key, required this.transaction, required this.onDelete});

  final TransactionModel transaction;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: FinovaColors.danger,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: () => openPage(context, TransactionDetailPage(transaction: transaction)),
        child: TransactionTile(
          title: transaction.title,
          subtitle: '${transaction.category} · ${FinovaFormat.date(transaction.date)}',
          amount: FinovaFormat.signed(transaction.amount, transaction.isExpense),
          icon: transaction.icon,
          expense: transaction.isExpense,
        ),
      ),
    );
  }
}

/// Rotating financial tips.
class _FinancialTipCard extends StatelessWidget {
  const _FinancialTipCard();

  static const _tips = [
    {'title': 'Save 20%', 'tip': 'Try saving at least 20% of your income each month — it adds up fast.'},
    {'title': 'Food Costs', 'tip': 'Track food expenses closely — they are often the biggest surprise.'},
    {'title': 'Set Limits', 'tip': 'Set budget limits per category to avoid overspending.'},
    {'title': 'Emergency Fund', 'tip': 'Build an emergency fund worth 3–6 months of expenses.'},
    {'title': 'Weekly Review', 'tip': 'Review your spending analytics weekly to spot patterns.'},
    {'title': 'Auto-Save', 'tip': 'Automate savings by treating them as a recurring "expense".'},
    {'title': 'Wait 24h', 'tip': 'Wait 24 hours before making any unplanned purchase over ৳1,000.'},
  ];

  @override
  Widget build(BuildContext context) {
    final tip = _tips[DateTime.now().day % _tips.length];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FinovaColors.emerald.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FinovaColors.emerald.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: FinovaColors.emerald.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.lightbulb_rounded, size: 20, color: FinovaColors.emerald),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tip: ${tip['title']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: FinovaColors.emerald)),
                const SizedBox(height: 3),
                Text(tip['tip']!, style: const TextStyle(fontSize: 13, height: 1.4, color: FinovaColors.navy)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
