import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../src/finova_shared.dart';

class SavingsGoalsPage extends StatelessWidget {
  const SavingsGoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final goals = provider.goals;

    return FinovaScaffold(
      title: 'Savings Goals',
      subtitle: 'Track milestones toward your targets',
      child: goals.isEmpty
          ? _EmptyGoals(
              error: provider.error,
              onAdd: () => _showAddGoalDialog(context, provider),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 90),
              children: [
                if (provider.error != null) ...[
                  ErrorBanner(message: provider.error!),
                  const SizedBox(height: 14),
                ],
                FinovaFadeSlide(
                  delayFactor: 0.0,
                  child: _OverallProgress(goals: goals),
                ),
                const SizedBox(height: 18),
                ...goals.asMap().entries.map((entry) {
                  final g = entry.value;
                  return FinovaFadeSlide(
                    delayFactor: (0.08 + entry.key * 0.04).clamp(0.0, 0.55),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _GoalCard(
                        goal: g,
                        onAddMoney: () => _showAddMoneyDialog(context, provider, g),
                        onDelete: () async {
                          try {
                            await provider.removeGoal(g['id'] as String);
                            if (!context.mounted) return;
                            showFinovaMessage(context, '${g['name']} goal removed.');
                          } catch (e) {
                            if (!context.mounted) return;
                            showFinovaMessage(context, 'Could not remove goal: $e');
                          }
                        },
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                FinovaSecondaryButton(
                  label: 'Add New Goal',
                  icon: Iconsax.add_circle,
                  onPressed: () => _showAddGoalDialog(context, provider),
                ),
              ],
            ),
    );
  }

  void _showAddGoalDialog(BuildContext context, TransactionProvider provider) {
    showDialog(
      context: context,
      builder: (_) => _AddGoalDialog(provider: provider),
    );
  }

  void _showAddMoneyDialog(
    BuildContext context,
    TransactionProvider provider,
    Map<String, dynamic> goal,
  ) {
    showDialog(
      context: context,
      builder: (_) => _AddMoneyDialog(provider: provider, goal: goal),
    );
  }
}

class _AddGoalDialog extends StatefulWidget {
  const _AddGoalDialog({required this.provider});

  final TransactionProvider provider;

  @override
  State<_AddGoalDialog> createState() => _AddGoalDialogState();
}

class _AddGoalDialogState extends State<_AddGoalDialog> {
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  String _selectedIcon = 'savings';
  String? _nameError;
  String? _targetError;

  static const _iconOptions = {
    'savings': Iconsax.dollar_circle,
    'home': Iconsax.home_2,
    'car': Iconsax.car,
    'travel': Iconsax.airplane,
    'education': Iconsax.teacher,
    'phone': Iconsax.mobile,
    'emergency': Iconsax.shield_tick,
    'other': Iconsax.star_1,
  };

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Please enter a goal name.');
      return;
    }
    final target = double.tryParse(_targetController.text.trim());
    if (target == null || target <= 0) {
      setState(() => _targetError = 'Please enter a valid positive target amount.');
      return;
    }
    try {
      await widget.provider.addGoal({
        'name': name,
        'target': target,
        'saved': 0,
        'icon': _selectedIcon,
      });
      if (!mounted) return;
      Navigator.pop(context);
      showFinovaMessage(context, 'Goal "$name" created!');
    } catch (e) {
      if (!mounted) return;
      setState(() => _targetError = 'Could not create goal: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Savings Goal', style: TextStyle(fontWeight: FontWeight.w800)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: 'Goal name',
                hintText: 'e.g. Emergency Fund',
                errorText: _nameError,
                filled: true,
                fillColor: FinovaColors.navySoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _targetController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) {
                if (_targetError != null) setState(() => _targetError = null);
              },
              decoration: InputDecoration(
                labelText: 'Target amount (৳)',
                prefixText: '৳ ',
                errorText: _targetError,
                filled: true,
                fillColor: FinovaColors.navySoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _iconOptions.entries.map((e) {
                final isSelected = _selectedIcon == e.key;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIcon = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? FinovaColors.emeraldSoft
                          : FinovaColors.navySoft,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(color: FinovaColors.emerald, width: 2)
                          : null,
                    ),
                    child: Icon(
                      e.value,
                      size: 20,
                      color: isSelected ? FinovaColors.emerald : FinovaColors.muted,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: _create,
          child: const Text('Create', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

class _AddMoneyDialog extends StatefulWidget {
  const _AddMoneyDialog({required this.provider, required this.goal});

  final TransactionProvider provider;
  final Map<String, dynamic> goal;

  @override
  State<_AddMoneyDialog> createState() => _AddMoneyDialogState();
}

class _AddMoneyDialogState extends State<_AddMoneyDialog> {
  final _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final amount = double.tryParse(_controller.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _errorText = 'Please enter a valid positive amount.');
      return;
    }
    try {
      final newSaved = (widget.goal['saved'] as double) + amount;
      await widget.provider.updateGoalSaved(widget.goal['id'] as String, newSaved);
      if (!mounted) return;
      Navigator.pop(context);
      showFinovaMessage(
        context,
        '${FinovaFormat.money(amount)} added to ${widget.goal['name']}',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorText = 'Could not update goal: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add to ${widget.goal['name']}', style: const TextStyle(fontWeight: FontWeight.w800)),
      content: TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) {
          if (_errorText != null) setState(() => _errorText = null);
        },
        decoration: InputDecoration(
          labelText: 'Amount (৳)',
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
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: _add,
          child: const Text('Add', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

class _OverallProgress extends StatelessWidget {
  const _OverallProgress({required this.goals});
  final List<Map<String, dynamic>> goals;

  @override
  Widget build(BuildContext context) {
    final totalTarget = goals.fold(0.0, (s, g) => s + (g['target'] as double));
    final totalSaved = goals.fold(0.0, (s, g) => s + (g['saved'] as double));
    final ratio = totalTarget > 0 ? (totalSaved / totalTarget).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [FinovaColors.emerald, Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: FinovaColors.emerald.withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Iconsax.flag, size: 16, color: Color(0xFF6EE7B7)),
              SizedBox(width: 6),
              Text('Overall Savings', style: TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${FinovaFormat.money(totalSaved)} / ${FinovaFormat.money(totalTarget)}',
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
            builder: (_, val, __) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: val,
                    minHeight: 10,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF6EE7B7)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(val * 100).toStringAsFixed(0)}% of target · ${goals.length} goals',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.onAddMoney, required this.onDelete});

  final Map<String, dynamic> goal;
  final VoidCallback onAddMoney;
  final VoidCallback onDelete;

  static const _iconMap = {
    'savings': Iconsax.dollar_circle,
    'home': Iconsax.home_2,
    'car': Iconsax.car,
    'travel': Iconsax.airplane,
    'education': Iconsax.teacher,
    'phone': Iconsax.mobile,
    'emergency': Iconsax.shield_tick,
    'other': Iconsax.star_1,
  };

  @override
  Widget build(BuildContext context) {
    final target = goal['target'] as double;
    final saved = goal['saved'] as double;
    final ratio = target > 0 ? (saved / target).clamp(0.0, 1.0) : 0.0;
    final isComplete = saved >= target && target > 0;
    final icon = _iconMap[goal['icon']] ?? Iconsax.dollar_circle;
    final accent = isComplete ? FinovaColors.emeraldVibrant : const Color(0xFF0D9488);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isComplete
              ? FinovaColors.emeraldVibrant.withValues(alpha: 0.45)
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
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 22, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal['name'] as String,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: FinovaColors.navy),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${FinovaFormat.money(saved)} of ${FinovaFormat.money(target)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: isComplete ? FinovaColors.emerald : FinovaColors.muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              if (isComplete)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: FinovaColors.emeraldSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Reached!', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: FinovaColors.emerald)),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (_, val, __) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: val,
                minHeight: 8,
                backgroundColor: FinovaColors.navySoft,
                valueColor: AlwaysStoppedAnimation(accent),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${(ratio * 100).toStringAsFixed(0)}% complete',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: FinovaColors.navy),
              ),
              const Spacer(),
              FinovaPressScale(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: FinovaColors.navySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Iconsax.trash, size: 18, color: FinovaColors.muted),
                ),
              ),
              const SizedBox(width: 10),
              FinovaPressScale(
                onTap: onAddMoney,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [FinovaColors.emeraldVibrant, FinovaColors.emerald],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconsax.add, size: 15, color: Colors.white),
                      SizedBox(width: 4),
                      Text('Deposit', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyGoals extends StatelessWidget {
  const _EmptyGoals({required this.onAdd, this.error});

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
              child: const Icon(Iconsax.flag, size: 36, color: FinovaColors.emerald),
            ),
            const SizedBox(height: 16),
            const Text('No savings goals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
            const SizedBox(height: 6),
            const Text(
              'Create goals like "Emergency Fund" or "New Laptop" and track your progress.',
              textAlign: TextAlign.center,
              style: TextStyle(color: FinovaColors.muted, height: 1.45),
            ),
            const SizedBox(height: 22),
            FinovaPrimaryButton(label: 'Create First Goal', icon: Iconsax.add, onPressed: onAdd),
          ],
        ),
      ),
    );
  }
}
