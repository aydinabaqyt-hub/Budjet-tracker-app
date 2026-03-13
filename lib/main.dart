 import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'kz_finance_app/app.dart';
import 'kz_finance_app/data/storage/finance_repository.dart';
import 'kz_finance_app/providers/finance_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('kk_KZ');
  Intl.defaultLocale = 'kk_KZ';

  final repository = FinanceRepository();

  runApp(
    ProviderScope(
      overrides: [
        financeRepositoryProvider.overrideWithValue(repository),
      ],
      child: const KzFinanceReplicaApp(),
    ),
  );
}