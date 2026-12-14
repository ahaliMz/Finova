import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';
import 'add_expense_page.dart';
import 'add_income_page.dart';
import 'dashboard_page.dart';

enum TxFilter { all, income, expense }

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({
    super.key,
    this.initialFilter = TxFilter.all,
  });

  final TxFilter initialFilter;

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _searchController = TextEditingController();
  late TxFilter _filter;
  String _query = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmBulkDelete({
    required String title,
    required String message,
    required String confirmLabel,
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              confirmLabel,
              style: const TextStyle(
                color: FinovaColors.danger,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      showFinovaMessage(context, successMessage);
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, 'Failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final lowerQuery = _query.trim().toLowerCase();

    final allForFilter = provider.transactions.where((t) {
      if (_filter == TxFilter.income && t.isExpense) return false;
      if (_filter == TxFilter.expense && !t.isExpense) return false;
      return true;
    }).toList();

    final filtered = allForFilter.where((t) {
      if (lowerQuery.isEmpty) return true;
      return t.title.toLowerCase().contains(lowerQuery) ||
          t.category.toLowerCase().contains(lowerQuery) ||
          t.note.toLowerCase().contains(lowerQuery);
    }).toList();

    final pageTitle = switch (_filter) {
      TxFilter.income => 'Income Dashboard',
      TxFilter.expense => 'Expense Dashboard',
      TxFilter.all => 'All Transactions',
    };

    final heroLabel = switch (_filter) {
      TxFilter.income => 'Total Income',
      TxFilter.expense => 'Total Expense',
      TxFilter.all => 'Net Balance',
    };

    final heroAmount = switch (_filter) {
      TxFilter.income => provider.totalIncome,
      TxFilter.expense => provider.totalExpense,
      TxFilter.all => provider.balance,
    };

    final heroColors = switch (_filter) {
      TxFilter.income => const [Color(0xFF065F46), Color(0xFF022C22)],
      TxFilter.expense => const [Color(0xFF9F1239), Color(0xFF4C0519)],
      TxFilter.all => const [FinovaColors.emerald, Color(0xFF0F172A)],
    };

    final hasMatchingForFilter = switch (_filter) {
      TxFilter.income => provider.transactions.any((t) => !t.isExpense),
      TxFilter.expense => provider.transactions.any((t) => t.isExpense),
      TxFilter.all => provider.transactions.isNotEmpty,
    };

    final hasAnyData = provider.transactions.isNotEmpty ||
        provider.budgets.isNotEmpty ||
        provider.goals.isNotEmpty;

    return FinovaScaffold(
      title: pageTitle,
      subtitle: '${filtered.length} entries · Tap to edit or swipe to delete',
      actions: [
        if (hasAnyData)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FinovaPressScale(
              onTap: _busy
                  ? null
                  : () => _confirmBulkDelete(
                        title: 'Reset All Profile Data?',
                        message:
                            'Are you sure you want to delete ALL income, expenses, budgets, and savings goals? This action cannot be undone.',
                        confirmLabel: 'Reset All',
                        action: () => provider.clearAllData(),
                        successMessage: 'All financial data has been cleared.',
                      ),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: FinovaColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: FinovaColors.danger.withValues(alpha: 0.25),
                  ),
                ),
                child: const Icon(
                  Iconsax.trash,
                  size: 18,
                  color: FinovaColors.danger,
                ),
              ),
            ),
          ),
      ],
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  // ── Summary Management Hero Card ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: heroColors,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: heroColors.first.withValues(alpha: 0.24),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              heroLabel,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                lowerQuery.isEmpty
                                    ? '${allForFilter.length} items'
                                    : '${filtered.length} of ${allForFilter.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        FinovaAnimatedMoney(
                          value: heroAmount,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _HeroActionPill(
                              icon: Iconsax.add,
                              label: _filter == TxFilter.expense
                                  ? 'Add Expense'
                                  : 'Add Income',
                              onTap: () => openPage(
                                context,
                                _filter == TxFilter.expense
                                    ? const AddExpensePage()
                                    : const AddIncomePage(),
                              ),
                            ),
                            if (hasMatchingForFilter)
                              _HeroActionPill(
                                icon: Iconsax.trash,
                                label: switch (_filter) {
                                  TxFilter.income => 'Delete All Income',
                                  TxFilter.expense => 'Delete All Expenses',
                                  TxFilter.all => 'Delete All Transactions',
                                },
                                danger: true,
                                onTap: _busy
                                    ? null
                                    : () {
                                        switch (_filter) {
                                          case TxFilter.income:
                                            _confirmBulkDelete(
                                              title: 'Delete All Income?',
                                              message:
                                                  'Are you sure you want to delete all recorded income entries?',
                                              confirmLabel: 'Delete All',
                                              action: () => provider.removeAllByType(
                                                isExpense: false,
                                              ),
                                              successMessage:
                                                  'All income entries deleted.',
                                            );
                                          case TxFilter.expense:
                                            _confirmBulkDelete(
                                              title: 'Delete All Expenses?',
                                              message:
                                                  'Are you sure you want to delete all recorded expense entries?',
                                              confirmLabel: 'Delete All',
                                              action: () => provider.removeAllByType(
                                                isExpense: true,
                                              ),
                                              successMessage:
                                                  'All expense entries deleted.',
                                            );
                                          case TxFilter.all:
                                            _confirmBulkDelete(
                                              title: 'Delete All Transactions?',
                                              message:
                                                  'Are you sure you want to delete every income and expense transaction?',
                                              confirmLabel: 'Delete All',
                                              action: () =>
                                                  provider.clearAllTransactions(),
                                              successMessage:
                                                  'All transactions deleted.',
                                            );
                                        }
                                      },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search by title, category, or note...',
                      prefixIcon: const Icon(Iconsax.search_normal_1),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Iconsax.close_circle),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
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
                        borderSide: const BorderSide(
                          color: FinovaColors.emeraldVibrant,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: _filter == TxFilter.all,
                        onTap: () => setState(() => _filter = TxFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Income',
                        selected: _filter == TxFilter.income,
                        onTap: () => setState(() => _filter = TxFilter.income),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Expense',
                        selected: _filter == TxFilter.expense,
                        onTap: () => setState(() => _filter = TxFilter.expense),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.search_status,
                      size: 52,
                      color: FinovaColors.muted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _filter == TxFilter.income
                          ? 'No income entries'
                          : _filter == TxFilter.expense
                              ? 'No expense entries'
                              : 'No matching transactions',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: FinovaColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Add a new entry or try another filter.',
                      style: TextStyle(color: FinovaColors.muted),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
              sliver: SliverList.builder(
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

class _HeroActionPill extends StatelessWidget {
  const _HeroActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return FinovaPressScale(
      onTap: onTap,
      scaleDown: 0.94,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: danger
              ? const Color(0xFFE11D48).withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: danger
                ? const Color(0xFFFDA4AF).withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.24),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FinovaPressScale(
      onTap: onTap,
      scaleDown: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? FinovaColors.emerald : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? FinovaColors.emerald : FinovaColors.border,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: FinovaColors.emerald.withValues(alpha: 0.22),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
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
