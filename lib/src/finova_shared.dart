import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// App-wide currency + date formatting helpers.
class FinovaFormat {
  static final _currency =
      NumberFormat.currency(locale: 'en_BD', symbol: '৳', decimalDigits: 2);
  static final _compact = NumberFormat.compactCurrency(
      locale: 'en_BD', symbol: '৳', decimalDigits: 0);
  static final _date = DateFormat('MMM dd, yyyy');

  /// e.g. ৳2,450.00
  static String money(double value) => _currency.format(value);

  /// e.g. ৳2.5K — for hero numbers / tight spaces.
  static String moneyCompact(double value) => _compact.format(value);

  /// Signed money with +/- prefix, for transaction rows.
  static String signed(double value, bool isExpense) {
    final sign = isExpense ? '-' : '+';
    return '$sign${money(value.abs())}';
  }

  static String date(DateTime d) => _date.format(d);
}

class FinovaColors {
  static const background = Color(0xFFF4F7FB);
  static const surface = Colors.white;
  static const emerald = Color(0xFF0C5B48);
  static const emeraldDark = Color(0xFF083A31);
  static const emeraldSoft = Color(0xFFDDF2EA);
  static const navy = Color(0xFF102033);
  static const navySoft = Color(0xFFE7EEF8);
  static const muted = Color(0xFF667084);
  static const border = Color(0xFFC9D3D8);
  static const success = Color(0xFF1DBF73);
  static const danger = Color(0xFFC12F2F);
}

void openPage(BuildContext context, Widget page) {
  Navigator.of(context).push(PageRouteBuilder(
    pageBuilder: (_, __, ___) => page,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (_, animation, __, child) {
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: child,
      );
    },
  ));
}

void showFinovaMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ));
}

class FinovaScaffold extends StatelessWidget {
  const FinovaScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.actions,
    this.showBack = true,
    this.showLogo = false,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget>? actions;
  final bool showBack;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FinovaColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: showBack,
        title: Row(
          children: [
            if (showLogo) ...[
              Image.asset('finova.png', width: 40, height: 40, fit: BoxFit.contain),
              const SizedBox(width: 12),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(fontSize: 14, color: FinovaColors.muted),
                  ),
              ],
            ),
          ],
        ),
        actions: actions,
      ),
      body: SafeArea(child: child),
    );
  }
}

class FinovaPrimaryButton extends StatelessWidget {
  const FinovaPrimaryButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: FinovaColors.emerald,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 0,
        ),
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class FinovaSecondaryButton extends StatelessWidget {
  const FinovaSecondaryButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: FinovaColors.navy,
          side: const BorderSide(color: FinovaColors.border),
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class FinovaInputField extends StatelessWidget {
  const FinovaInputField({
    super.key,
    required this.label,
    required this.hintText,
    this.prefix,
    this.suffix,
    this.maxLines = 1,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
  });

  final String label;
  final String hintText;
  final Widget? prefix;
  final Widget? suffix;
  final int maxLines;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: FinovaColors.navy)),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: prefix,
            suffixIcon: suffix,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            border: _border(),
            enabledBorder: _border(),
            focusedBorder: _border(color: FinovaColors.emerald, width: 1.4),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border({Color color = FinovaColors.border, double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, required this.action});

  final String title;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
        if (action.isNotEmpty)
          Text(action, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: FinovaColors.emerald)),
      ],
    );
  }
}

class SecurityCard extends StatelessWidget {
  const SecurityCard({super.key, required this.title, required this.subtitle, required this.icon});

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF5FF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD7E2F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: FinovaColors.emerald, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(subtitle, style: const TextStyle(fontSize: 13.5, height: 1.4, color: FinovaColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Reusable components used by the dashboard and forms
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.title, required this.subtitle, required this.amount, required this.icon, this.expense = false});

  final String title;
  final String subtitle;
  final String amount;
  final IconData icon;
  final bool expense;

  @override
  Widget build(BuildContext context) {
    final amountColor = expense ? FinovaColors.danger : FinovaColors.emerald;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: FinovaColors.navySoft, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: FinovaColors.navy, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12.5, color: FinovaColors.muted)),
              ],
            ),
          ),
          Text(amount, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: amountColor)),
        ],
      ),
    );
  }
}

class BudgetCard extends StatelessWidget {
  const BudgetCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Housing', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              Text('90% Used', style: TextStyle(fontSize: 12.5, color: FinovaColors.muted)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const LinearProgressIndicator(
              minHeight: 10,
              value: 0.9,
              backgroundColor: Color(0xFFE5ECF5),
              valueColor: AlwaysStoppedAnimation<Color>(FinovaColors.emerald),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Remaining: \$350.00', style: TextStyle(fontSize: 13, color: FinovaColors.muted)),
              Text('Budget limit: \$2,000.00', style: TextStyle(fontSize: 13, color: FinovaColors.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class SummaryTile extends StatelessWidget {
  const SummaryTile({super.key, required this.title, required this.value, required this.accent});

  final String title;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 13, color: FinovaColors.muted)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: accent)),
        ],
      ),
    );
  }
}

class CategoryChooser extends StatelessWidget {
  const CategoryChooser({super.key, required this.title, required this.items, required this.icons, required this.selectedIndex, this.useGrid = false, this.onSelected});

  final String title;
  final List<String> items;
  final List<IconData> icons;
  final int selectedIndex;
  final bool useGrid;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
        const SizedBox(height: 12),
        useGrid
            ? GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
                children: List.generate(items.length, (index) => CategoryTile(label: items[index], icon: icons[index], selected: index == selectedIndex, onTap: onSelected == null ? null : () => onSelected!(index))),
              )
            : Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List.generate(items.length, (index) {
                  return SizedBox(width: 124, child: CategoryTile(label: items[index], icon: icons[index], selected: index == selectedIndex, onTap: onSelected == null ? null : () => onSelected!(index)));
                }),
              ),
      ],
    );
  }
}

class CategoryTile extends StatelessWidget {
  const CategoryTile({required this.label, required this.icon, required this.selected, this.onTap, super.key});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? FinovaColors.emerald : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? FinovaColors.emerald : FinovaColors.border.withValues(alpha: 0.7)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? Colors.white : FinovaColors.navy),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: selected ? Colors.white : FinovaColors.navy)),
          ],
        ),
      ),
    );
  }
}

/// Editable amount hero — big centered text field with a ৳ prefix.
class AmountInputHero extends StatelessWidget {
  const AmountInputHero({super.key, required this.label, required this.controller, required this.amountColor});

  final String label;
  final TextEditingController controller;
  final Color amountColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: FinovaColors.muted, letterSpacing: 1.4)),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: amountColor),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: '0',
              hintStyle: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: amountColor.withValues(alpha: 0.25)),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('৳', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: amountColor)),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 40),
            ),
          ),
        ],
      ),
    );
  }
}

/// A tappable field that shows the chosen date and opens a date picker.
class DatePickerField extends StatelessWidget {
  const DatePickerField({super.key, required this.date, required this.onTap});

  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Date of Transaction', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: FinovaColors.navy)),
        const SizedBox(height: 10),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: FinovaColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, color: FinovaColors.muted),
                const SizedBox(width: 12),
                Text(FinovaFormat.date(date), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: FinovaColors.navy)),
                const Spacer(),
                const Icon(Icons.expand_more_rounded, color: FinovaColors.muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class RecurringCard extends StatelessWidget {
  const RecurringCard({super.key, this.value = false, this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          const Icon(Icons.autorenew_rounded, color: FinovaColors.navy),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recurring Income', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                SizedBox(height: 4),
                Text('Set as monthly salary or regular payment', style: TextStyle(color: FinovaColors.muted)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.balance, required this.income, required this.expense});

  final double balance;
  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [FinovaColors.emerald, FinovaColors.emeraldDark]),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Current Balance', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
          const SizedBox(height: 8),
          Text(FinovaFormat.money(balance), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: MiniStat(label: 'Total Income', value: FinovaFormat.money(income))),
              const SizedBox(width: 14),
              Expanded(child: MiniStat(label: 'Total Expense', value: FinovaFormat.money(expense))),
            ],
          ),
        ],
      ),
    );
  }
}

class MiniStat extends StatelessWidget {
  const MiniStat({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class QuickAction extends StatelessWidget {
  const QuickAction({required this.title, required this.icon, required this.onTap, super.key});

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: FinovaColors.navySoft, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: FinovaColors.navy, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
          ],
        ),
      ),
    );
  }
}

class PinDot extends StatelessWidget {
  const PinDot({required this.active, super.key});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: active ? FinovaColors.emerald : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: active ? const Color(0xFFB9E7D7) : FinovaColors.border, width: 2),
      ),
    );
  }
}

class Keypad extends StatelessWidget {
  const Keypad({super.key});

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '⌫', '0', '◌'];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: keys.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemBuilder: (context, index) {
        return Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
          ),
          child: Text(keys[index], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: FinovaColors.navy)),
        );
      },
    );
  }
}

// Analytics: donut + legend of expense spending, driven by real data.
class SpendingCard extends StatelessWidget {
  const SpendingCard({super.key, required this.byCategory, required this.total});

  final Map<String, double> byCategory;
  final double total;

  static const _palette = [
    FinovaColors.emerald,
    Color(0xFF47D49A),
    Color(0xFF6B7388),
    Color(0xFF123B67),
    Color(0xFFE0A458),
    Color(0xFFC66B6B),
    Color(0xFFD4DDD8),
  ];

  @override
  Widget build(BuildContext context) {
    // Sort categories by amount, biggest first, for a stable legend + donut.
    final entries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Build sweep gradient stops proportional to each category.
    final colors = <Color>[];
    final stops = <double>[];
    double acc = 0;
    for (var i = 0; i < entries.length; i++) {
      final color = _palette[i % _palette.length];
      final fraction = total == 0 ? 0 : entries[i].value / total;
      colors.add(color);
      stops.add(acc.toDouble());
      acc += fraction;
      colors.add(color);
      stops.add(acc.clamp(0, 1).toDouble());
    }
    if (colors.isEmpty) {
      colors.addAll([FinovaColors.border, FinovaColors.border]);
      stops.addAll([0, 1]);
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FinovaColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Spending by Category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(colors: colors, stops: stops),
              ),
              child: Center(
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 12, color: FinovaColors.muted)),
                      const SizedBox(height: 6),
                      Text(FinovaFormat.moneyCompact(total), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: FinovaColors.navy)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(entries.length, (i) {
            final e = entries[i];
            final pct = total == 0 ? 0 : (e.value / total * 100).round();
            return _CategoryLine(
              label: e.key,
              amount: '${FinovaFormat.money(e.value)} ($pct%)',
              color: _palette[i % _palette.length],
            );
          }),
        ],
      ),
    );
  }
}

class _CategoryLine extends StatelessWidget {
  const _CategoryLine({required this.label, required this.amount, required this.color});

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
          Text(amount, style: const TextStyle(fontSize: 13, color: FinovaColors.muted)),
        ],
      ),
    );
  }
}
