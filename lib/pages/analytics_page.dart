import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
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
      subtitle: 'Spending insights & category breakdown',
      child: byCategory.isEmpty
          ? _EmptyAnalytics(error: provider.error)
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 114),
              children: [
                if (provider.error != null) ...[
                  ErrorBanner(message: provider.error!),
                  const SizedBox(height: 14),
                ],
                FinovaFadeSlide(
                  delayFactor: 0.0,
                  child: _SummaryHeader(
                    income: provider.totalIncome,
                    expense: provider.totalExpense,
                    balance: provider.balance,
                  ),
                ),
                const SizedBox(height: 16),
                FinovaFadeSlide(
                  delayFactor: 0.10,
                  child: SpendingCard(byCategory: byCategory, total: total),
                ),
                const SizedBox(height: 16),
                FinovaFadeSlide(
                  delayFactor: 0.18,
                  child: _TopExpenses(
                    transactions: provider.transactions,
                    totalExpense: total,
                  ),
                ),
              ],
            ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({
    required this.income,
    required this.expense,
    required this.balance,
  });

  final double income;
  final double expense;
  final double balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [FinovaColors.emerald, Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: FinovaColors.navy.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Iconsax.activity, size: 16, color: Color(0xFF6EE7B7)),
              SizedBox(width: 6),
              Text(
                'Net Cash Flow',
                style: TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FinovaAnimatedMoney(
            value: balance,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: MiniStat(
                    label: 'Income',
                    value: FinovaFormat.money(income),
                    icon: Iconsax.money_recive,
                    iconColor: const Color(0xFF6EE7B7),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: MiniStat(
                    label: 'Expense',
                    value: FinovaFormat.money(expense),
                    icon: Iconsax.money_send,
                    iconColor: const Color(0xFFFDA4AF),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopExpenses extends StatelessWidget {
  const _TopExpenses({
    required this.transactions,
    required this.totalExpense,
  });

  final List<TransactionModel> transactions;
  final double totalExpense;

  @override
  Widget build(BuildContext context) {
    final expenses = transactions.where((t) => t.isExpense).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    final top = expenses.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FinovaColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x050F172A),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Iconsax.trend_down, size: 20, color: FinovaColors.danger),
              SizedBox(width: 8),
              Text(
                'Top Expenses',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: FinovaColors.navy),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (top.isEmpty)
            const Text('No expenses recorded yet.', style: TextStyle(color: FinovaColors.muted))
          else
            ...top.map((t) {
              final share = totalExpense > 0 ? (t.amount / totalExpense).clamp(0.0, 1.0) : 0.0;
              final catColor = t.categoryColor;
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: catColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(t.icon, size: 20, color: catColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: FinovaColors.navy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${t.category} · ${FinovaFormat.date(t.date)}',
                                style: const TextStyle(fontSize: 12, color: FinovaColors.muted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          FinovaFormat.signed(t.amount, true),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: FinovaColors.danger,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: share,
                        minHeight: 4,
                        backgroundColor: FinovaColors.navySoft,
                        valueColor: AlwaysStoppedAnimation<Color>(catColor),
                      ),
                    ),
                  ],
                ),
              );
            }),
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
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: FinovaColors.emeraldSoft,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Iconsax.chart_2, size: 36, color: FinovaColors.emerald),
            ),
            const SizedBox(height: 16),
            const Text(
              'No spending to analyze yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FinovaColors.navy),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add a few expenses and your interactive spending breakdown will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: FinovaColors.muted, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
