import 'package:flutter/material.dart';

import '../../core/constants/category_catalog.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/transaction_model.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.currencyCode,
    this.onTap,
  });

  final TransactionModel transaction;
  final String currencyCode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final category = CategoryCatalog.byId(transaction.categoryId);
    final isIncome = transaction.type == TransactionType.income;
    final amountColor = isIncome
        ? const Color(0xFF2E7D32)
        : const Color(0xFFC62828);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: category.color.withValues(alpha: 0.15),
          foregroundColor: category.color,
          child: Icon(category.icon, size: 20),
        ),
        title: Text(
          transaction.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${category.label} • ${Formatters.shortDate(transaction.date)}',
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'}${Formatters.currency(transaction.amount, currencyCode)}',
          style: TextStyle(color: amountColor, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
