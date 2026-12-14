import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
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

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _firstName() {
    try {
      final name = FirebaseAuth.instance.currentUser?.displayName?.trim();
      if (name != null && name.isNotEmpty) {
        return name.split(' ').first;
      }
    } catch (_) {}
    return 'Finova';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final firstName = _firstName();

    return Scaffold(
      backgroundColor: FinovaColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 74,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: FinovaColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x080F172A),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Image.asset('finova.png', width: 28, height: 28, fit: BoxFit.contain),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_greeting()}, $firstName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                      color: FinovaColors.navy,
                    ),
                  ),
                  const Text(
                    'Personal Finance Overview',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: FinovaColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FinovaPressScale(
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Sign Out?', style: TextStyle(fontWeight: FontWeight.w800)),
                    content: const Text('You will need to log in again.'),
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
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: FinovaColors.border),
                ),
                child: const Icon(
                  Iconsax.logout,
                  size: 19,
                  color: FinovaColors.navy,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: provider.loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 114),
                children: [
                  if (provider.error != null) ...[
                    ErrorBanner(message: provider.error!),
                    const SizedBox(height: 14),
                  ],
                  FinovaFadeSlide(
                    delayFactor: 0.0,
                    child: BalanceCard(
                      balance: provider.balance,
                      income: provider.totalIncome,
                      expense: provider.totalExpense,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FinovaFadeSlide(
                    delayFactor: 0.10,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: QuickAction(
                                title: 'Add Income',
                                icon: Iconsax.money_recive,
                                accent: FinovaColors.emeraldVibrant,
                                onTap: () => openPage(context, const AddIncomePage()),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: QuickAction(
                                title: 'Add Expense',
                                icon: Iconsax.money_send,
                                accent: FinovaColors.danger,
                                onTap: () => openPage(context, const AddExpensePage()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: QuickAction(
                                title: 'Analytics',
                                icon: Iconsax.chart_21,
                                accent: const Color(0xFF2563EB),
                                onTap: () => openPage(context, const AnalyticsPage()),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: QuickAction(
                                title: 'Budgets',
                                icon: Iconsax.wallet_2,
                                accent: const Color(0xFF8B5CF6),
                                onTap: () => openPage(context, const BudgetPage()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: QuickAction(
                                title: 'PDF Reports',
                                icon: Iconsax.document_text,
                                accent: const Color(0xFFF97316),
                                onTap: () => openPage(context, const ReportPage()),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: QuickAction(
                                title: 'Savings Goals',
                                icon: Iconsax.flag,
                                accent: const Color(0xFF0D9488),
                                onTap: () => openPage(context, const SavingsGoalsPage()),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  FinovaFadeSlide(
                    delayFactor: 0.18,
                    child: Row(
                      children: [
                        Expanded(
                          child: SummaryTile(
                            title: 'Total Income',
                            value: FinovaFormat.money(provider.totalIncome),
                            accent: FinovaColors.emeraldVibrant,
                            icon: Iconsax.trend_up,
                            onTap: () => openPage(
                              context,
                              const TransactionsPage(initialFilter: TxFilter.income),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SummaryTile(
                            title: 'Total Expense',
                            value: FinovaFormat.money(provider.totalExpense),
                            accent: FinovaColors.danger,
                            icon: Iconsax.trend_down,
                            onTap: () => openPage(
                              context,
                              const TransactionsPage(initialFilter: TxFilter.expense),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  FinovaFadeSlide(
                    delayFactor: 0.24,
                    child: SectionTitle(
                      title: 'Recent Transactions',
                      action: provider.transactions.isNotEmpty ? 'See All' : '',
                      onActionTap: () => openPage(context, const TransactionsPage()),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (provider.transactions.isEmpty)
                    const FinovaFadeSlide(
                      delayFactor: 0.28,
                      child: _EmptyTransactions(),
                    )
                  else
                    ...provider.transactions.take(15).toList().asMap().entries.map(
                          (entry) => FinovaFadeSlide(
                            delayFactor: (0.26 + entry.key * 0.03).clamp(0.0, 0.65),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: DismissibleTransaction(
                                transaction: entry.value,
                                onDelete: () => context.read<TransactionProvider>().remove(entry.value.id),
                              ),
                            ),
                          ),
                        ),
                  const SizedBox(height: 14),
                  const FinovaFadeSlide(
                    delayFactor: 0.35,
                    child: _FinancialTipCard(),
                  ),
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
      padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FinovaColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: FinovaColors.emeraldSoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Iconsax.receipt_2, size: 30, color: FinovaColors.emerald),
          ),
          const SizedBox(height: 14),
          const Text(
            'No transactions yet',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: FinovaColors.navy),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap the + button below or "Add Income" / "Add Expense" to record your first entry.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: FinovaColors.muted, height: 1.45),
          ),
        ],
      ),
    );
  }
}

/// A transaction row that asks confirmation before deleting on swipe.
class DismissibleTransaction extends StatelessWidget {
  const DismissibleTransaction({
    super.key,
    required this.transaction,
    required this.onDelete,
  });

  final TransactionModel transaction;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete Item?', style: TextStyle(fontWeight: FontWeight.w800)),
          content: Text(
            'Are you sure you want to delete "${transaction.title}" (${FinovaFormat.signed(transaction.amount, transaction.isExpense)})?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: FinovaColors.danger, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: FinovaColors.danger,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Delete',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
            ),
            SizedBox(width: 6),
            Icon(Iconsax.trash, color: Colors.white, size: 19),
          ],
        ),
      ),
      onDismissed: (_) async {
        final messenger = ScaffoldMessenger.of(context);
        try {
          await onDelete();
          showFinovaSnackBar(messenger, 'Transaction deleted.');
        } catch (e) {
          showFinovaSnackBar(messenger, 'Could not delete: $e');
        }
      },
      child: FinovaPressScale(
        onTap: () => openPage(context, TransactionDetailPage(transaction: transaction)),
        scaleDown: 0.985,
        child: TransactionTile(
          title: transaction.title,
          subtitle: '${transaction.category} · ${FinovaFormat.date(transaction.date)}',
          amount: FinovaFormat.signed(transaction.amount, transaction.isExpense),
          icon: transaction.icon,
          expense: transaction.isExpense,
          accentColor: transaction.categoryColor,
          recurring: transaction.recurring,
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
        gradient: LinearGradient(
          colors: [
            FinovaColors.emeraldSoft.withValues(alpha: 0.55),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: FinovaColors.emerald.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: FinovaColors.emerald,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Iconsax.lamp_on, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SMART TIP · ${tip['title']!.toUpperCase()}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: FinovaColors.emerald,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  tip['tip']!,
                  style: const TextStyle(fontSize: 13, height: 1.4, color: FinovaColors.navy),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
