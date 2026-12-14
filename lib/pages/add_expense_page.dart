import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';

import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  static const _categories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Medicine',
    'Education',
    'Entertainment',
    'Others',
  ];

  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  int _selectedCategory = 0;
  DateTime _date = DateTime.now();
  bool _saving = false;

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

  Future<void> _saveExpense() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      showFinovaMessage(context, 'Please enter a valid amount.');
      return;
    }

    setState(() => _saving = true);
    final category = _categories[_selectedCategory];
    final customTitle = _titleController.text.trim();
    final tx = TransactionModel(
      id: '',
      title: customTitle.isEmpty ? category : customTitle,
      amount: amount,
      category: category,
      date: _date,
      isExpense: true,
      note: _noteController.text.trim(),
    );

    try {
      await context.read<TransactionProvider>().add(tx);
      if (!mounted) return;
      showFinovaMessage(context, 'Expense saved successfully.');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, 'Could not save: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final icons = _categories
        .map((c) => TransactionModel.iconForCategory(c, true))
        .toList();
    final colors = _categories
        .map((c) => TransactionModel.colorForCategory(c, true))
        .toList();

    return FinovaScaffold(
      title: 'Add Expense',
      subtitle: 'Record spending with category & notes',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          FinovaFadeSlide(
            delayFactor: 0.0,
            child: AmountInputHero(
              label: 'Expense Amount',
              controller: _amountController,
              amountColor: FinovaColors.danger,
            ),
          ),
          const SizedBox(height: 18),
          FinovaFadeSlide(
            delayFactor: 0.08,
            child: FinovaInputField(
              label: 'Title (Optional)',
              hintText: 'e.g. Grocery Shopping',
              prefix: const Icon(Iconsax.edit_2),
              controller: _titleController,
            ),
          ),
          const SizedBox(height: 18),
          FinovaFadeSlide(
            delayFactor: 0.14,
            child: CategoryChooser(
              title: 'Category',
              selectedIndex: _selectedCategory,
              items: _categories,
              icons: icons,
              colors: colors,
              useGrid: true,
              onSelected: (i) => setState(() => _selectedCategory = i),
            ),
          ),
          const SizedBox(height: 18),
          FinovaFadeSlide(
            delayFactor: 0.20,
            child: DatePickerField(date: _date, onTap: _pickDate),
          ),
          const SizedBox(height: 16),
          FinovaFadeSlide(
            delayFactor: 0.24,
            child: FinovaInputField(
              label: 'Add Note (Optional)',
              hintText: 'What was this for?',
              prefix: const Icon(Iconsax.note_text),
              maxLines: 3,
              controller: _noteController,
            ),
          ),
          const SizedBox(height: 20),
          FinovaFadeSlide(
            delayFactor: 0.28,
            child: FinovaPrimaryButton(
              label: _saving ? 'Saving...' : 'Save Expense',
              icon: Iconsax.tick_circle,
              onPressed: _saving ? () {} : _saveExpense,
            ),
          ),
        ],
      ),
    );
  }
}
