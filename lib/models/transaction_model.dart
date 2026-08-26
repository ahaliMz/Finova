import 'package:flutter/material.dart';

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

  /// A reasonable icon for a category, used across the UI.
  IconData get icon => iconForCategory(category, isExpense);

  static IconData iconForCategory(String category, bool isExpense) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant_rounded;
      case 'transport':
        return Icons.directions_bus_rounded;
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'bills':
        return Icons.receipt_long_rounded;
      case 'medicine':
        return Icons.medical_services_outlined;
      case 'education':
        return Icons.school_outlined;
      case 'entertainment':
        return Icons.movie_outlined;
      case 'salary':
        return Icons.payments_outlined;
      case 'freelancing':
        return Icons.laptop_mac_outlined;
      case 'business':
        return Icons.storefront_outlined;
      case 'bonus':
        return Icons.card_giftcard_outlined;
      default:
        return isExpense ? Icons.more_horiz_rounded : Icons.category_outlined;
    }
  }
}
