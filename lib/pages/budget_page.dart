import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';

class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final now = DateTime.now();
    final monthLabel = DateFormat('MMMM yyyy').format(now);
    final budgets = provider.budgets;
    final spent = provider.expenseByCategoryForMonth(now);
    final allCategories = {...budgets.keys, ...spent.keys}.toList()..sort();

    return FinovaScaffold(
      title: 'Budgets',
      subtitle: 'Monthly spending limits · $monthLabel',
      child: allCategories.isEmpty
          ? _EmptyBudgets(
              error: provider.error,
              onAdd: () => _showAddBudgetDialog(context, provider),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
              children: [
                if (provider.error != null) ...[
                  ErrorBanner(message: provider.error!),
                  const SizedBox(height: 14),
                ],
                _OverviewCard(
                  budgets: budgets,
                  spent: spent,
                  monthLabel: monthLabel,
                ),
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
    const categories = [
      'Food',
      'Transport',
      'Shopping',
      'Bills',
      'Medicine',
      'Education',
      'Entertainment',
      'Others',
    ];
    final existing = provider.budgets.keys.toSet();
    final available = categories.where((c) => !existing.contains(c)).toList();

    if (available.isEmpty) {
      showFinovaMessage(context, 'All categories already have budgets!');
      return;
    }

    showDialog(
      context: context,
      builder: (_) => _AddBudgetDialog(
        available: available,
        provider: provider,
      ),
    );
  }

  void _showSetBudgetDialog(
    BuildContext context,
    TransactionProvider provider,
    String category,
    double current,
  ) {
    showDialog(
      context: context,
      builder: (_) => _EditBudgetDialog(
        provider: provider,
        category: category,
        current: current,
      ),
    );
  }
}

class _AddBudgetDialog extends StatefulWidget {
  const _AddBudgetDialog({
    required this.available,
    required this.provider,
  });

  final List<String> available;
  final TransactionProvider provider;

  @override
  State<_AddBudgetDialog> createState() => _AddBudgetDialogState();
}

class _AddBudgetDialogState extends State<_AddBudgetDialog> {
  late String _selected;
  final _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selected = widget.available.first;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      showFinovaMessage(context, 'Please enter a valid positive amount.');
      return;
    }
    try {
      await widget.provider.setBudget(_selected, amount);
      if (!mounted) return;
      Navigator.pop(context);
      showFinovaMessage(context, 'Budget set for $_selected');
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, 'Could not save budget: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Budget', style: TextStyle(fontWeight: FontWeight.w800)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _selected,
            decoration: InputDecoration(
              labelText: 'Category',
              filled: true,
              fillColor: FinovaColors.navySoft,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            items: widget.available
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selected = v);
            },
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Monthly limit (৳)',
              prefixText: '৳ ',
              filled: true,
              fillColor: FinovaColors.navySoft,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: _save,
          child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

class _EditBudgetDialog extends StatefulWidget {
  const _EditBudgetDialog({
    required this.provider,
    required this.category,
    required this.current,
  });

  final TransactionProvider provider;
  final String category;
  final double current;

  @override
  State<_EditBudgetDialog> createState() => _EditBudgetDialogState();
}

class _EditBudgetDialogState extends State<_EditBudgetDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.current > 0 ? widget.current.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _remove() async {
    try {
      await widget.provider.removeBudget(widget.category);
      if (!mounted) return;
      Navigator.pop(context);
      showFinovaMessage(context, '${widget.category} budget removed');
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, 'Could not remove budget: $e');
    }
  }

  Future<void> _save() async {
    final amount = double.tryParse(_controller.text.trim());
    if (amount == null || amount <= 0) {
      showFinovaMessage(context, 'Please enter a valid positive amount.');
      return;
    }
    try {
      await widget.provider.setBudget(widget.category, amount);
      if (!mounted) return;
      Navigator.pop(context);
      showFinovaMessage(context, '${widget.category} budget updated');
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, 'Could not update budget: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.category} Budget', style: const TextStyle(fontWeight: FontWeight.w800)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Monthly limit (৳)',
          prefixText: '৳ ',
          filled: true,
          fillColor: FinovaColors.navySoft,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        if (widget.current > 0)
          TextButton(
            onPressed: _remove,
            child: const Text('Remove', style: TextStyle(color: FinovaColors.danger)),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: _save,
          child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

// ── Overview ──
class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.budgets,
    required this.spent,
    required this.monthLabel,
  });

  final Map<String, double> budgets;
  final Map<String, double> spent;
  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    final totalBudget = budgets.values.fold(0.0, (s, v) => s + v);
    final totalSpent = budgets.keys.fold(0.0, (s, k) => s + (spent[k] ?? 0));
    final ratio = totalBudget > 0 ? (totalSpent / totalBudget).clamp(0.0, 1.0) : 0.0;
    final overBudget = totalSpent > totalBudget && totalBudget > 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: overBudget
              ? [FinovaColors.danger, const Color(0xFFB91C1C)]
              : [FinovaColors.emerald, const Color(0xFF123B67)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            overBudget ? 'Over Budget! ($monthLabel)' : 'Budget Health ($monthLabel)',
            style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            '${FinovaFormat.money(totalSpent)} / ${FinovaFormat.money(totalBudget)}',
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
          ),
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
          Text(
            '${(ratio * 100).toStringAsFixed(0)}% used',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ── Single budget tile ──
class _BudgetTile extends StatelessWidget {
  const _BudgetTile({
    required this.category,
    required this.limit,
    required this.spent,
    required this.onEdit,
  });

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
          border: Border.all(
            color: overBudget
                ? FinovaColors.danger.withValues(alpha: 0.4)
                : FinovaColors.border.withValues(alpha: 0.7),
          ),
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
                    decoration: BoxDecoration(
                      color: FinovaColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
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
  const _EmptyBudgets({required this.onAdd, this.error});

  final VoidCallback onAdd;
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
            const Icon(Icons.account_balance_wallet_outlined, size: 56, color: FinovaColors.muted),
            const SizedBox(height: 14),
            const Text('No budgets set', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
            const SizedBox(height: 6),
            const Text(
              'Set monthly category limits to track and control your spending.',
              textAlign: TextAlign.center,
              style: TextStyle(color: FinovaColors.muted, height: 1.4),
            ),
            const SizedBox(height: 20),
            FinovaPrimaryButton(
              label: 'Set First Budget',
              icon: Icons.add_rounded,
              onPressed: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}
