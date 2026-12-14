import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';
import 'dashboard_page.dart';

enum _TxFilter { all, income, expense }

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _searchController = TextEditingController();
  _TxFilter _filter = _TxFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final lowerQuery = _query.trim().toLowerCase();

    final filtered = provider.transactions.where((t) {
      if (_filter == _TxFilter.income && t.isExpense) return false;
      if (_filter == _TxFilter.expense && !t.isExpense) return false;
      if (lowerQuery.isEmpty) return true;
      return t.title.toLowerCase().contains(lowerQuery) ||
          t.category.toLowerCase().contains(lowerQuery) ||
          t.note.toLowerCase().contains(lowerQuery);
    }).toList();

    return FinovaScaffold(
      title: 'All Transactions',
      subtitle: '${filtered.length} entries',
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search by title, category, or note...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                      borderSide: const BorderSide(color: FinovaColors.emerald, width: 1.4),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _FilterChip(
                      label: 'All',
                      selected: _filter == _TxFilter.all,
                      onTap: () => setState(() => _filter = _TxFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Income',
                      selected: _filter == _TxFilter.income,
                      onTap: () => setState(() => _filter = _TxFilter.income),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Expense',
                      selected: _filter == _TxFilter.expense,
                      onTap: () => setState(() => _filter = _TxFilter.expense),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off_rounded, size: 52, color: FinovaColors.muted),
                          SizedBox(height: 12),
                          Text(
                            'No matching transactions',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: FinovaColors.navy),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Try another search term or filter.',
                            style: TextStyle(color: FinovaColors.muted),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final tx = filtered[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: DismissibleTransaction(
                          transaction: tx,
                          onDelete: () => context.read<TransactionProvider>().remove(tx.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? FinovaColors.emerald : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? FinovaColors.emerald : FinovaColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : FinovaColors.navy,
          ),
        ),
      ),
    );
  }
}
