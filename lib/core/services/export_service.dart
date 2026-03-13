import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/models/transaction_model.dart';

class ExportService {
  const ExportService();

  Future<String> exportTransactionsToCsv(
    List<TransactionModel> transactions,
  ) async {
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File(
      '${directory.path}/budget_tracker_transactions_$timestamp.csv',
    );

    final buffer = StringBuffer()
      ..writeln('id,title,amount,type,category,date,note,payment_method');

    for (final transaction in transactions) {
      buffer.writeln(
        '${_escape(transaction.id)},'
        '${_escape(transaction.title)},'
        '${transaction.amount.toStringAsFixed(2)},'
        '${transaction.type.name},'
        '${_escape(transaction.categoryId)},'
        '${transaction.date.toIso8601String()},'
        '${_escape(transaction.note)},'
        '${_escape(transaction.paymentMethod ?? '')}',
      );
    }

    await file.writeAsString(buffer.toString());
    return file.path;
  }

  String _escape(String value) {
    final sanitized = value.replaceAll('"', '""');
    return '"$sanitized"';
  }
}
