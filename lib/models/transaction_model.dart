import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// A single income or expense entry.
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isExpense,
    this.note = '',
    this.recurring = false,
  });

  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isExpense;
  final String note;
  final bool recurring;

  /// Signed amount: negative for expenses, positive for income.
  double get signedAmount => isExpense ? -amount : amount;

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.millisecondsSinceEpoch,
      'isExpense': isExpense,
      'note': note,
      'recurring': recurring,
    };
  }

  factory TransactionModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return TransactionModel(
      id: id,
      title: (map['title'] ?? map['category'] ?? 'Transaction').toString(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      category: (map['category'] ?? 'Others').toString(),
      date: DateTime.fromMillisecondsSinceEpoch(
        (map['date'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      ),
      isExpense: map['isExpense'] == true,
      note: (map['note'] ?? '').toString(),
      recurring: map['recurring'] == true,
    );
  }

  /// Modern rounded icon for the transaction category.
  IconData get icon => iconForCategory(category, isExpense);

  /// Distinct accent color for the transaction category.
  Color get categoryColor => colorForCategory(category, isExpense);

  static IconData iconForCategory(String category, bool isExpense) {
    switch (category.toLowerCase()) {
      case 'food':
        return Iconsax.coffee;
      case 'transport':
        return Iconsax.bus;
      case 'shopping':
        return Iconsax.shopping_bag;
      case 'bills':
        return Iconsax.receipt_text;
      case 'medicine':
        return Iconsax.health;
      case 'education':
        return Iconsax.teacher;
      case 'entertainment':
        return Iconsax.video_play;
      case 'salary':
        return Iconsax.wallet_money;
      case 'freelancing':
        return Iconsax.monitor;
      case 'business':
        return Iconsax.shop;
      case 'bonus':
        return Iconsax.gift;
      default:
        return isExpense ? Iconsax.category_2 : Iconsax.coin_1;
    }
  }

  static Color colorForCategory(String category, bool isExpense) {
    switch (category.toLowerCase()) {
      case 'food':
        return const Color(0xFFF97316);
      case 'transport':
        return const Color(0xFF0EA5E9);
      case 'shopping':
        return const Color(0xFFEC4899);
      case 'bills':
        return const Color(0xFF8B5CF6);
      case 'medicine':
        return const Color(0xFFEF4444);
      case 'education':
        return const Color(0xFF6366F1);
      case 'entertainment':
        return const Color(0xFFF59E0B);
      case 'salary':
        return const Color(0xFF059669);
      case 'freelancing':
        return const Color(0xFF0D9488);
      case 'business':
        return const Color(0xFF2563EB);
      case 'bonus':
        return const Color(0xFF10B981);
      default:
        return isExpense
            ? const Color(0xFF64748B)
            : const Color(0xFF059669);
    }
  }
}
