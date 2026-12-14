import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';

import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';

class TransactionDetailPage extends StatefulWidget {
  const TransactionDetailPage({super.key, required this.transaction});

  final TransactionModel transaction;

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  static const _expenseCategories = [
    'Food', 'Transport', 'Shopping', 'Bills',
    'Medicine', 'Education', 'Entertainment', 'Others',
  ];
  static const _incomeCategories = [
    'Salary', 'Freelancing', 'Business', 'Bonus', 'Others',
  ];

  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late String _category;
  late DateTime _date;
  late bool _recurring;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    _titleController = TextEditingController(text: tx.title);
    _amountController = TextEditingController(
      text: tx.amount % 1 == 0
          ? tx.amount.toStringAsFixed(0)
          : tx.amount.toStringAsFixed(2),
    );
    _noteController = TextEditingController(text: tx.note);
    _category = tx.category;
    _date = tx.date;
    _recurring = tx.recurring;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      showFinovaMessage(context, 'Enter a valid amount.');
      return;
    }
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      showFinovaMessage(context, 'Title cannot be empty.');
      return;
    }

    setState(() => _saving = true);
    final updated = TransactionModel(
      id: widget.transaction.id,
      title: title,
      amount: amount,
      category: _category,
      date: _date,
      isExpense: widget.transaction.isExpense,
      note: _noteController.text.trim(),
      recurring: _recurring,
    );

    try {
      await context.read<TransactionProvider>().update(updated);
      if (!mounted) return;
      showFinovaMessage(context, 'Transaction updated.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, 'Could not update: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final provider = context.read<TransactionProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction?', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('This cannot be undone.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: FinovaColors.danger)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await provider.remove(widget.transaction.id);
      if (!mounted) return;
      showFinovaMessage(context, 'Transaction deleted.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, 'Could not delete: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tx = widget.transaction;
    final baseCategories = tx.isExpense ? _expenseCategories : _incomeCategories;
    final categories = baseCategories.contains(_category)
        ? baseCategories
        : [...baseCategories, _category];
    final catColor = TransactionModel.colorForCategory(_category, tx.isExpense);

    return FinovaScaffold(
      title: tx.isExpense ? 'Edit Expense' : 'Edit Income',
      subtitle: '$_category · ${FinovaFormat.date(_date)}',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          // ─── Type badge ───
          FinovaFadeSlide(
            delayFactor: 0.0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: catColor.withValues(alpha: 0.25)),
                boxShadow: [
                  BoxShadow(
                    color: catColor.withValues(alpha: 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      TransactionModel.iconForCategory(_category, tx.isExpense),
                      color: catColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_category, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
                        const SizedBox(height: 3),
                        Text(
                          tx.isExpense ? 'Expense Entry' : 'Income Entry',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: tx.isExpense ? FinovaColors.danger : FinovaColors.emeraldVibrant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: (tx.isExpense ? FinovaColors.danger : FinovaColors.emeraldVibrant).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tx.isExpense ? 'Outflow' : 'Inflow',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: tx.isExpense ? FinovaColors.danger : FinovaColors.emeraldVibrant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          FinovaFadeSlide(
            delayFactor: 0.08,
            child: FinovaInputField(
              label: 'Title',
              hintText: 'Transaction title',
              prefix: const Icon(Iconsax.edit_2),
              controller: _titleController,
            ),
          ),

          const SizedBox(height: 16),

          FinovaFadeSlide(
            delayFactor: 0.12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Category', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: FinovaColors.navy)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: FinovaColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: FinovaColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: FinovaColors.emeraldVibrant, width: 1.5),
                    ),
                  ),
                  items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _category = val);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          FinovaFadeSlide(
            delayFactor: 0.16,
            child: AmountInputHero(
              label: 'Amount',
              controller: _amountController,
              amountColor: tx.isExpense ? FinovaColors.danger : FinovaColors.emeraldVibrant,
            ),
          ),

          const SizedBox(height: 16),

          FinovaFadeSlide(
            delayFactor: 0.20,
            child: DatePickerField(date: _date, onTap: _pickDate),
          ),

          const SizedBox(height: 16),

          FinovaFadeSlide(
            delayFactor: 0.24,
            child: FinovaInputField(
              label: 'Note',
              hintText: 'Optional note...',
              prefix: const Icon(Iconsax.note_text),
              controller: _noteController,
            ),
          ),

          const SizedBox(height: 16),

          FinovaFadeSlide(
            delayFactor: 0.28,
            child: RecurringCard(
              value: _recurring,
              title: tx.isExpense ? 'Recurring Expense' : 'Recurring Income',
              subtitle: tx.isExpense
                  ? 'Mark as regular monthly bill or expense'
                  : 'Set as monthly salary or regular payment',
              onChanged: (v) => setState(() => _recurring = v),
            ),
          ),

          const SizedBox(height: 20),

          FinovaPrimaryButton(
            label: _saving ? 'Saving...' : 'Save Changes',
            icon: Iconsax.tick_circle,
            onPressed: _saving ? () {} : _save,
          ),
          const SizedBox(height: 12),
          FinovaSecondaryButton(
            label: 'Delete Transaction',
            icon: Iconsax.trash,
            onPressed: _delete,
          ),
        ],
      ),
    );
  }
}
