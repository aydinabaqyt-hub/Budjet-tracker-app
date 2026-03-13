import 'package:flutter/material.dart';

import 'transaction_model.dart';

enum CategoryUsage { income, expense, both }

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.usage,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
  final CategoryUsage usage;

  bool supports(TransactionType type) {
    return switch (usage) {
      CategoryUsage.both => true,
      CategoryUsage.income => type == TransactionType.income,
      CategoryUsage.expense => type == TransactionType.expense,
    };
  }
}
