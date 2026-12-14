import 'package:flutter/material.dart';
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
    'Food', 'Transport', 'Shopping', 'Bills',
    'Medicine', 'Education', 'Entertainment', 'Others',
  ];
  static const _icons = [
    Icons.restaurant_rounded, Icons.directions_bus_rounded,
    Icons.shopping_bag_rounded, Icons.receipt_long_rounded,
    Icons.medical_services_outlined, Icons.school_outlined,
    Icons.movie_outlined, Icons.more_horiz_rounded,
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
    return FinovaScaffold(
      title: 'Add Expense',
      subtitle: 'Add title, notes, date, and category',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          AmountInputHero(
            label: 'Expense Amount',
            controller: _amountController,
            amountColor: FinovaColors.danger,
          ),
          const SizedBox(height: 18),
          FinovaInputField(
            label: 'Title (Optional)',
            hintText: 'e.g. Grocery Shopping',
            prefix: const Icon(Icons.edit_outlined),
            controller: _titleController,
          ),
          const SizedBox(height: 18),
          CategoryChooser(
            title: 'Category',
            selectedIndex: _selectedCategory,
            items: _categories,
            icons: _icons,
            useGrid: true,
            onSelected: (i) => setState(() => _selectedCategory = i),
          ),
          const SizedBox(height: 18),
          DatePickerField(date: _date, onTap: _pickDate),
          const SizedBox(height: 16),
          FinovaInputField(
            label: 'Add Note (Optional)',
            hintText: 'What was this for?',
            prefix: const Icon(Icons.notes_outlined),
            maxLines: 3,
            controller: _noteController,
          ),
          const SizedBox(height: 18),
          FinovaPrimaryButton(
            label: _saving ? 'Saving...' : 'Save Expense',
            icon: Icons.check_circle_outline,
            onPressed: _saving ? () {} : _saveExpense,
          ),
        ],
      ),
    );
  }
}
