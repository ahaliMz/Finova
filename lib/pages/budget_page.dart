import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';

class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final budgets = provider.budgets;
    final spent = provider.expenseByCategory;
    final allCategories = {...budgets.keys, ...spent.keys}.toList()..sort();

    return FinovaScaffold(
      title: 'Budgets',
      subtitle: 'Set spending limits per category',
      child: allCategories.isEmpty
          ? const _EmptyBudgets()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
              children: [
                // ─── Overview card ───
                _OverviewCard(budgets: budgets, spent: spent),
                const SizedBox(height: 18),
                ...allCategories.map((cat) {
                  final limit = budgets[cat] ?? 0;
                  final used = spent[cat] ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _BudgetTile(
                      category: cat,
                      limit: limit,
                      spent: used,
                      onEdit: () => _showSetBudgetDialog(context, provider, cat, limit),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                FinovaSecondaryButton(
                  label: 'Add Budget Category',
                  icon: Icons.add_rounded,
                  onPressed: () => _showAddBudgetDialog(context, provider),
                ),
              ],
            ),
    );
  }

  void _showAddBudgetDialog(BuildContext context, TransactionProvider provider) {
    final categories = ['Food', 'Transport', 'Shopping', 'Bills', 'Medicine', 'Education', 'Entertainment', 'Others'];
    final existing = provider.budgets.keys.toSet();
    final available = categories.where((c) => !existing.contains(c)).toList();

    if (available.isEmpty) {
      showFinovaMessage(context, 'All categories already have budgets!');
      return;
    }

    String selected = available.first;
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Set Budget', style: TextStyle(fontWeight: FontWeight.w800)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selected,
                decoration: InputDecoration(
                  labelText: 'Category',
                  filled: true,
                  fillColor: FinovaColors.navySoft,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
                items: available.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setDialogState(() => selected = v!),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Monthly limit (৳)',
                  prefixText: '৳ ',
                  filled: true,
                  fillColor: FinovaColors.navySoft,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text.trim());
                if (amount != null && amount > 0) {
                  await provider.setBudget(selected, amount);
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  showFinovaMessage(ctx, 'Budget set for $selected');
                }
              },
              child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  void _showSetBudgetDialog(BuildContext context, TransactionProvider provider, String category, double current) {
    final controller = TextEditingController(text: current > 0 ? current.toStringAsFixed(0) : '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$category Budget', style: const TextStyle(fontWeight: FontWeight.w800)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Monthly limit (৳)',
            prefixText: '৳ ',
            filled: true,
            fillColor: FinovaColors.navySoft,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await provider.removeBudget(category);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              showFinovaMessage(ctx, '$category budget removed');
            },
            child: const Text('Remove', style: TextStyle(color: FinovaColors.danger)),
          ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text.trim());
              if (amount != null && amount > 0) {
                await provider.setBudget(category, amount);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                showFinovaMessage(ctx, '$category budget updated');
              }
            },
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

// ── Overview ──
class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.budgets, required this.spent});

  final Map<String, double> budgets;
  final Map<String, double> spent;

  @override
  Widget build(BuildContext context) {
    final totalBudget = budgets.values.fold(0.0, (s, v) => s + v);
    final totalSpent = budgets.keys.fold(0.0, (s, k) => s + (spent[k] ?? 0));
    final ratio = totalBudget > 0 ? (totalSpent / totalBudget).clamp(0.0, 1.0) : 0.0;
    final overBudget = totalSpent > totalBudget && totalBudget > 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: overBudget ? [FinovaColors.danger, const Color(0xFFB91C1C)] : [FinovaColors.emerald, const Color(0xFF123B67)]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(overBudget ? 'Over Budget!' : 'Budget Health', style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('${FinovaFormat.money(totalSpent)} / ${FinovaFormat.money(totalBudget)}',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(overBudget ? Colors.yellow : Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text('${(ratio * 100).toStringAsFixed(0)}% used', style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ── Single budget tile ──
class _BudgetTile extends StatelessWidget {
  const _BudgetTile({required this.category, required this.limit, required this.spent, required this.onEdit});

  final String category;
  final double limit;
  final double spent;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final hasLimit = limit > 0;
    final ratio = hasLimit ? (spent / limit).clamp(0.0, 1.5) : 0.0;
    final overBudget = spent > limit && hasLimit;
    final barColor = overBudget ? FinovaColors.danger : FinovaColors.emerald;

    return GestureDetector(
      onTap: onEdit,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: overBudget ? FinovaColors.danger.withValues(alpha: 0.4) : FinovaColors.border.withValues(alpha: 0.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: overBudget ? FinovaColors.danger.withValues(alpha: 0.1) : FinovaColors.navySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _categoryIcon(category),
                    size: 18,
                    color: overBudget ? FinovaColors.danger : FinovaColors.navy,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                        hasLimit
                            ? '${FinovaFormat.money(spent)} of ${FinovaFormat.money(limit)}'
                            : '${FinovaFormat.money(spent)} spent · No limit',
                        style: TextStyle(fontSize: 12.5, color: overBudget ? FinovaColors.danger : FinovaColors.muted),
                      ),
                    ],
                  ),
                ),
                if (overBudget)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: FinovaColors.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: const Text('Over!', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: FinovaColors.danger)),
                  ),
              ],
            ),
            if (hasLimit) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: ratio.clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: FinovaColors.navySoft,
                  valueColor: AlwaysStoppedAnimation(barColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String cat) {
    const map = {
      'Food': Icons.restaurant_rounded,
      'Transport': Icons.directions_bus_rounded,
      'Shopping': Icons.shopping_bag_rounded,
      'Bills': Icons.receipt_long_rounded,
      'Medicine': Icons.medication_rounded,
      'Education': Icons.school_rounded,
      'Entertainment': Icons.movie_rounded,
      'Others': Icons.category_rounded,
    };
    return map[cat] ?? Icons.category_rounded;
  }
}

// ── Empty state ──
class _EmptyBudgets extends StatelessWidget {
  const _EmptyBudgets();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_balance_wallet_outlined, size: 56, color: FinovaColors.muted),
            const SizedBox(height: 14),
            const Text('No budgets set', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
            const SizedBox(height: 6),
            const Text('Add expenses first, then set category budgets to track your spending limits.',
                textAlign: TextAlign.center, style: TextStyle(color: FinovaColors.muted, height: 1.4)),
            const SizedBox(height: 20),
            FinovaPrimaryButton(
              label: 'Set First Budget',
              icon: Icons.add_rounded,
              onPressed: () {
                // Re-trigger via the page's method — but since we're in empty state,
                // the user needs to add expenses first.
                showFinovaMessage(context, 'Add some expenses first, then come back to set budgets.');
              },
            ),
          ],
        ),
      ),
    );
  }
}
