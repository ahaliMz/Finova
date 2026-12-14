import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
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
    'Salary',
    'Freelancing',
    'Business',
    'Bonus',
    'Others',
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
    final icons = _categories
        .map((c) => TransactionModel.iconForCategory(c, false))
        .toList();
    final colors = _categories
        .map((c) => TransactionModel.colorForCategory(c, false))
        .toList();

    return FinovaScaffold(
      title: 'Add Income',
      subtitle: 'Record salary, freelancing, business, or bonus',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          FinovaFadeSlide(
            delayFactor: 0.0,
            child: AmountInputHero(
              label: 'Income Amount',
              controller: _amountController,
              amountColor: FinovaColors.emeraldVibrant,
            ),
          ),
          const SizedBox(height: 18),
          FinovaFadeSlide(
            delayFactor: 0.08,
            child: FinovaInputField(
              label: 'Title (Optional)',
              hintText: 'e.g. Monthly Salary',
              prefix: const Icon(Iconsax.edit_2),
              controller: _titleController,
            ),
          ),
          const SizedBox(height: 18),
          FinovaFadeSlide(
            delayFactor: 0.14,
            child: CategoryChooser(
              title: 'Income Category',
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
              label: 'Note (Optional)',
              hintText: 'Source of income...',
              prefix: const Icon(Iconsax.note_text),
              controller: _noteController,
            ),
          ),
          const SizedBox(height: 16),
          FinovaFadeSlide(
            delayFactor: 0.28,
            child: RecurringCard(
              value: _recurring,
              onChanged: (v) => setState(() => _recurring = v),
            ),
          ),
          const SizedBox(height: 20),
          FinovaFadeSlide(
            delayFactor: 0.32,
            child: FinovaPrimaryButton(
              label: _saving ? 'Saving...' : 'Save Income',
              icon: Iconsax.tick_circle,
              onPressed: _saving ? () {} : _saveIncome,
            ),
          ),
        ],
      ),
    );
  }
}
