import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final byCategory = provider.expenseByCategory;
    final total = provider.totalExpense;

    return FinovaScaffold(
      title: 'Analytics',
      subtitle: 'Spending insights and comparisons',
      child: byCategory.isEmpty
          ? _EmptyAnalytics(error: provider.error)
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                if (provider.error != null) ...[
                  ErrorBanner(message: provider.error!),
                  const SizedBox(height: 14),
                ],
                _SummaryHeader(
                  income: provider.totalIncome,
                  expense: provider.totalExpense,
                  balance: provider.balance,
                ),
                const SizedBox(height: 16),
                SpendingCard(byCategory: byCategory, total: total),
                const SizedBox(height: 16),
                _TopExpenses(transactions: provider.transactions),
              ],
            ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.income, required this.expense, required this.balance});

  final double income;
  final double expense;
  final double balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [FinovaColors.emerald, Color(0xFF123B67)]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Net Balance', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(FinovaFormat.money(balance), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: MiniStat(label: 'Income', value: FinovaFormat.money(income))),
              const SizedBox(width: 14),
              Expanded(child: MiniStat(label: 'Expense', value: FinovaFormat.money(expense))),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopExpenses extends StatelessWidget {
  const _TopExpenses({required this.transactions});

  final List<TransactionModel> transactions;

  @override
  Widget build(BuildContext context) {
    final expenses = transactions.where((t) => t.isExpense).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    final top = expenses.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Top Expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          if (top.isEmpty)
            const Text('No expenses recorded yet.', style: TextStyle(color: FinovaColors.muted))
          else
            ...top.map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: FinovaColors.navySoft, borderRadius: BorderRadius.circular(12)),
                      child: Icon(t.icon, size: 20, color: FinovaColors.navy),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text('${t.category} · ${FinovaFormat.date(t.date)}', style: const TextStyle(fontSize: 12.5, color: FinovaColors.muted)),
                        ],
                      ),
                    ),
                    Text(FinovaFormat.signed(t.amount, true), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyAnalytics extends StatelessWidget {
  const _EmptyAnalytics({this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (error != null) ...[
              ErrorBanner(message: error!),
              const SizedBox(height: 20),
            ],
            const Icon(Icons.bar_chart_rounded, size: 56, color: FinovaColors.muted),
            const SizedBox(height: 14),
            const Text('No spending to analyze yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
            const SizedBox(height: 6),
            const Text('Add a few expenses and your spending breakdown will appear here.', textAlign: TextAlign.center, style: TextStyle(color: FinovaColors.muted, height: 1.4)),
          ],
        ),
      ),
    );
  }
}
