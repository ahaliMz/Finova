import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';

class AddIncomePage extends StatefulWidget {
  const AddIncomePage({super.key});

  @override
  State<AddIncomePage> createState() => _AddIncomePageState();
}

class _AddIncomePageState extends State<AddIncomePage> {
  static const _categories = [
    'Salary', 'Freelancing', 'Business', 'Bonus', 'Others',
  ];
  static const _icons = [
    Icons.payments_outlined, Icons.laptop_mac_outlined,
    Icons.storefront_outlined, Icons.card_giftcard_outlined,
    Icons.category_outlined,
  ];

  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  int _selectedCategory = 0;
  DateTime _date = DateTime.now();
  bool _recurring = false;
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

  Future<void> _saveIncome() async {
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
      isExpense: false,
      note: _noteController.text.trim(),
      recurring: _recurring,
    );

    try {
      await context.read<TransactionProvider>().add(tx);
      if (!mounted) return;
      showFinovaMessage(context, 'Income saved successfully.');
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
      title: 'Add Income',
      subtitle: 'Record salary, freelancing, business, or bonus payments',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          AmountInputHero(
            label: 'Enter Amount',
            controller: _amountController,
            amountColor: FinovaColors.emerald,
          ),
          const SizedBox(height: 18),
          FinovaInputField(
            label: 'Title (Optional)',
            hintText: 'e.g. Monthly Salary',
            prefix: const Icon(Icons.edit_outlined),
            controller: _titleController,
          ),
          const SizedBox(height: 18),
          CategoryChooser(
            title: 'Income Category',
            selectedIndex: _selectedCategory,
            items: _categories,
            icons: _icons,
            onSelected: (i) => setState(() => _selectedCategory = i),
          ),
          const SizedBox(height: 18),
          DatePickerField(date: _date, onTap: _pickDate),
          const SizedBox(height: 16),
          FinovaInputField(
            label: 'Note (Optional)',
            hintText: 'Source of income...',
            prefix: const Icon(Icons.notes_rounded),
            controller: _noteController,
          ),
          const SizedBox(height: 16),
          RecurringCard(
            value: _recurring,
            onChanged: (v) => setState(() => _recurring = v),
          ),
          const SizedBox(height: 18),
          FinovaPrimaryButton(
            label: _saving ? 'Saving...' : 'Save Income',
            icon: Icons.check_circle_outline,
            onPressed: _saving ? () {} : _saveIncome,
          ),
        ],
      ),
    );
  }
}
