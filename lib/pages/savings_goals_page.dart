import 'package:flutter/material.dart';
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
      subtitle: 'Track progress toward your financial targets',
      child: goals.isEmpty
          ? _EmptyGoals(onAdd: () => _showAddGoalDialog(context, provider))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
              children: [
                _OverallProgress(goals: goals),
                const SizedBox(height: 18),
                ...goals.map((g) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _GoalCard(
                        goal: g,
                        onAddMoney: () => _showAddMoneyDialog(context, provider, g),
                        onDelete: () async {
                          await provider.removeGoal(g['id']);
                          if (!context.mounted) return;
                          showFinovaMessage(context, '${g['name']} goal removed.');
                        },
                      ),
                    )),
                const SizedBox(height: 8),
                FinovaSecondaryButton(
                  label: 'Add New Goal',
                  icon: Icons.add_rounded,
                  onPressed: () => _showAddGoalDialog(context, provider),
                ),
              ],
            ),
    );
  }

  void _showAddGoalDialog(BuildContext context, TransactionProvider provider) {
    final nameController = TextEditingController();
    final targetController = TextEditingController();
    String selectedIcon = 'savings';

    final iconOptions = {
      'savings': Icons.savings_rounded,
      'home': Icons.home_rounded,
      'car': Icons.directions_car_rounded,
      'travel': Icons.flight_rounded,
      'education': Icons.school_rounded,
      'phone': Icons.phone_android_rounded,
      'emergency': Icons.health_and_safety_rounded,
      'other': Icons.star_rounded,
    };

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Savings Goal', style: TextStyle(fontWeight: FontWeight.w800)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Goal name',
                    hintText: 'e.g. Emergency Fund',
                    filled: true,
                    fillColor: FinovaColors.navySoft,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: targetController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Target amount (৳)',
                    prefixText: '৳ ',
                    filled: true,
                    fillColor: FinovaColors.navySoft,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: iconOptions.entries.map((e) {
                    final isSelected = selectedIcon == e.key;
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedIcon = e.key),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isSelected ? FinovaColors.emerald.withValues(alpha: 0.15) : FinovaColors.navySoft,
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected ? Border.all(color: FinovaColors.emerald, width: 2) : null,
                        ),
                        child: Icon(e.value, size: 20, color: isSelected ? FinovaColors.emerald : FinovaColors.muted),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final target = double.tryParse(targetController.text.trim());
                if (name.isEmpty || target == null || target <= 0) return;
                await provider.addGoal({'name': name, 'target': target, 'saved': 0, 'icon': selectedIcon});
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                showFinovaMessage(ctx, 'Goal "$name" created!');
              },
              child: const Text('Create', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddMoneyDialog(BuildContext context, TransactionProvider provider, Map<String, dynamic> goal) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add to ${goal['name']}', style: const TextStyle(fontWeight: FontWeight.w800)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Amount (৳)',
            prefixText: '৳ ',
            filled: true,
            fillColor: FinovaColors.navySoft,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text.trim());
              if (amount == null || amount <= 0) return;
              final newSaved = (goal['saved'] as double) + amount;
              await provider.updateGoalSaved(goal['id'], newSaved);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              showFinovaMessage(ctx, '৳${amount.toStringAsFixed(0)} added to ${goal['name']}');
            },
            child: const Text('Add', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

// ── Overall progress card ──
class _OverallProgress extends StatelessWidget {
  const _OverallProgress({required this.goals});
  final List<Map<String, dynamic>> goals;

  @override
  Widget build(BuildContext context) {
    final totalTarget = goals.fold(0.0, (s, g) => s + (g['target'] as double));
    final totalSaved = goals.fold(0.0, (s, g) => s + (g['saved'] as double));
    final ratio = totalTarget > 0 ? (totalSaved / totalTarget).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [FinovaColors.emerald, Color(0xFF123B67)]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Overall Savings', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('${FinovaFormat.money(totalSaved)} / ${FinovaFormat.money(totalTarget)}',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text('${(ratio * 100).toStringAsFixed(0)}% of target · ${goals.length} goals',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ── Single goal card ──
class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.onAddMoney, required this.onDelete});

  final Map<String, dynamic> goal;
  final VoidCallback onAddMoney;
  final VoidCallback onDelete;

  static const _iconMap = {
    'savings': Icons.savings_rounded,
    'home': Icons.home_rounded,
    'car': Icons.directions_car_rounded,
    'travel': Icons.flight_rounded,
    'education': Icons.school_rounded,
    'phone': Icons.phone_android_rounded,
    'emergency': Icons.health_and_safety_rounded,
    'other': Icons.star_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final target = goal['target'] as double;
    final saved = goal['saved'] as double;
    final ratio = target > 0 ? (saved / target).clamp(0.0, 1.0) : 0.0;
    final isComplete = saved >= target && target > 0;
    final icon = _iconMap[goal['icon']] ?? Icons.savings_rounded;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isComplete ? FinovaColors.emerald.withValues(alpha: 0.4) : FinovaColors.border.withValues(alpha: 0.7)),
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
                  color: isComplete ? FinovaColors.emerald.withValues(alpha: 0.12) : FinovaColors.navySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 22, color: isComplete ? FinovaColors.emerald : FinovaColors.navy),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text('${FinovaFormat.money(saved)} of ${FinovaFormat.money(target)}',
                        style: TextStyle(fontSize: 13, color: isComplete ? FinovaColors.emerald : FinovaColors.muted)),
                  ],
                ),
              ),
              if (isComplete)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: FinovaColors.emerald.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Text('Done!', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: FinovaColors.emerald)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: FinovaColors.navySoft,
              valueColor: AlwaysStoppedAnimation(isComplete ? FinovaColors.emerald : FinovaColors.navy),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('${(ratio * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: FinovaColors.navy)),
              const Spacer(),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(Icons.delete_outline_rounded, size: 20, color: FinovaColors.muted),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onAddMoney,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: FinovaColors.emerald, borderRadius: BorderRadius.circular(10)),
                  child: const Text('+ Add', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Empty state ──
class _EmptyGoals extends StatelessWidget {
  const _EmptyGoals({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.savings_outlined, size: 56, color: FinovaColors.muted),
            const SizedBox(height: 14),
            const Text('No savings goals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
            const SizedBox(height: 6),
            const Text('Create goals like "Emergency Fund" or "New Laptop" and track your progress.',
                textAlign: TextAlign.center, style: TextStyle(color: FinovaColors.muted, height: 1.4)),
            const SizedBox(height: 20),
            FinovaPrimaryButton(label: 'Create First Goal', icon: Icons.add_rounded, onPressed: onAdd),
          ],
        ),
      ),
    );
  }
}
