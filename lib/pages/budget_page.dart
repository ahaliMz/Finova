import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';

class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key, this.showBack = true});

  final bool showBack;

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
      subtitle: 'Monthly limits · $monthLabel',
      showBack: showBack,
      child: allCategories.isEmpty
          ? _EmptyBudgets(
              error: provider.error,
              onAdd: () => _showAddBudgetDialog(context, provider),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 114),
              children: [
                if (provider.error != null) ...[
                  ErrorBanner(message: provider.error!),
                  const SizedBox(height: 14),
                ],
                FinovaFadeSlide(
                  delayFactor: 0.0,
                  child: _OverviewCard(
                    budgets: budgets,
                    spent: spent,
                    monthLabel: monthLabel,
                  ),
                ),
                const SizedBox(height: 18),
                ...allCategories.asMap().entries.map((entry) {
                  final cat = entry.value;
                  final limit = budgets[cat] ?? 0;
                  final used = spent[cat] ?? 0;
                  return FinovaFadeSlide(
                    delayFactor: (0.08 + entry.key * 0.04).clamp(0.0, 0.55),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _BudgetTile(
                        category: cat,
                        limit: limit,
                        spent: used,
                        onEdit: () => _showSetBudgetDialog(context, provider, cat, limit),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                FinovaSecondaryButton(
                  label: 'Add Budget Category',
                  icon: Iconsax.add_circle,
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
  String? _errorText;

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
      setState(() => _errorText = 'Please enter a valid positive amount.');
      return;
    }
    try {
      await widget.provider.setBudget(_selected, amount);
      if (!mounted) return;
      Navigator.pop(context);
      showFinovaMessage(context, 'Budget set for $_selected');
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorText = 'Could not save budget: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Monthly Budget', style: TextStyle(fontWeight: FontWeight.w800)),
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
            onChanged: (_) {
              if (_errorText != null) setState(() => _errorText = null);
            },
            decoration: InputDecoration(
              labelText: 'Monthly limit (৳)',
              prefixText: '৳ ',
              errorText: _errorText,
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
  String? _errorText;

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
      setState(() => _errorText = 'Could not remove budget: $e');
    }
  }

  Future<void> _save() async {
    final amount = double.tryParse(_controller.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _errorText = 'Please enter a valid positive amount.');
      return;
    }
    try {
      await widget.provider.setBudget(widget.category, amount);
      if (!mounted) return;
      Navigator.pop(context);
      showFinovaMessage(context, '${widget.category} budget updated');
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorText = 'Could not update budget: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.category} Budget', style: const TextStyle(fontWeight: FontWeight.w800)),
      content: TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) {
          if (_errorText != null) setState(() => _errorText = null);
        },
        decoration: InputDecoration(
          labelText: 'Monthly limit (৳)',
          prefixText: '৳ ',
          errorText: _errorText,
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
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: overBudget
              ? [FinovaColors.danger, const Color(0xFF9F1239)]
              : [FinovaColors.emerald, const Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: (overBudget ? FinovaColors.danger : FinovaColors.emerald).withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    overBudget ? Iconsax.warning_2 : Iconsax.verify,
                    size: 16,
                    color: overBudget ? Colors.amberAccent : const Color(0xFF6EE7B7),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    overBudget ? 'Over Budget' : 'Budget Health',
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  monthLabel,
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${FinovaFormat.money(totalSpent)} / ${FinovaFormat.money(totalBudget)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 14),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (_, val, __) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: val,
                      minHeight: 10,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation(
                        overBudget ? Colors.amberAccent : const Color(0xFF6EE7B7),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(val * 100).toStringAsFixed(0)}% of monthly limit used',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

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
    final ratio = hasLimit ? (spent / limit).clamp(0.0, 1.0) : 0.0;
    final overBudget = spent > limit && hasLimit;
    final catColor = TransactionModel.colorForCategory(category, true);
    final barColor = overBudget ? FinovaColors.danger : catColor;

    return FinovaPressScale(
      onTap: onEdit,
      scaleDown: 0.985,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: overBudget
                ? FinovaColors.danger.withValues(alpha: 0.4)
                : FinovaColors.border,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x050F172A),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (overBudget ? FinovaColors.danger : catColor).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    TransactionModel.iconForCategory(category, true),
                    size: 21,
                    color: overBudget ? FinovaColors.danger : catColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: FinovaColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasLimit
                            ? '${FinovaFormat.money(spent)} of ${FinovaFormat.money(limit)}'
                            : '${FinovaFormat.money(spent)} spent · Tap to set limit',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: overBudget ? FinovaColors.danger : FinovaColors.muted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                if (overBudget)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: FinovaColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Over!',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: FinovaColors.danger),
                    ),
                  )
                else if (hasLimit)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${(ratio * 100).round()}%',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: catColor),
                    ),
                  ),
              ],
            ),
            if (hasLimit) ...[
              const SizedBox(height: 12),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: ratio),
                duration: const Duration(milliseconds: 550),
                curve: Curves.easeOutCubic,
                builder: (_, val, __) => ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: val,
                    minHeight: 7,
                    backgroundColor: FinovaColors.navySoft,
                    valueColor: AlwaysStoppedAnimation(barColor),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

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
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: FinovaColors.emeraldSoft,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Iconsax.wallet_2,
                size: 36,
                color: FinovaColors.emerald,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No budgets set',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FinovaColors.navy),
            ),
            const SizedBox(height: 6),
            const Text(
              'Set monthly category limits to track and control your spending.',
              textAlign: TextAlign.center,
              style: TextStyle(color: FinovaColors.muted, height: 1.45),
            ),
            const SizedBox(height: 22),
            FinovaPrimaryButton(
              label: 'Set First Budget',
              icon: Iconsax.add,
              onPressed: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}
