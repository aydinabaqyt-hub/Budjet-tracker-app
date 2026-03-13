import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/wallet_model.dart';
import '../../providers/finance_providers.dart';
import '../../theme/formatters.dart';

Future<void> showTransferSheet(
  BuildContext context,
  WidgetRef ref, {
  String? initialFromWalletId,
  String? initialToWalletId,
  DateTime? initialDate,
}) async {
  final wallets = ref.read(walletsProvider);
  if (wallets.length < 2) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Аударым үшін кемі екі әмиян керек.')),
    );
    return;
  }

  final amountController = TextEditingController();
  final noteController = TextEditingController();
  var fromWalletId = _resolveFromWalletId(wallets, initialFromWalletId);
  var toWalletId = _resolveToWalletId(wallets, fromWalletId, initialToWalletId);
  var transferDate = initialDate ?? DateTime.now();
  bool saving = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xFF1A1D24),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final toItems = wallets
              .where((wallet) => wallet.id != fromWalletId)
              .toList(growable: false);

          if (toItems.every((wallet) => wallet.id != toWalletId) &&
              toItems.isNotEmpty) {
            toWalletId = toItems.first.id;
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.of(context).viewInsets.bottom + 12,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF555B69),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Center(
                    child: Text(
                      'Әмияндар арасында аударым',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Сома (₸)'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: fromWalletId,
                    decoration: const InputDecoration(
                      labelText: 'Қай әмияннан',
                    ),
                    items: wallets
                        .map(
                          (wallet) => DropdownMenuItem<String>(
                            value: wallet.id,
                            child: Text(wallet.name),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) => setSheetState(() {
                      if (value == null) {
                        return;
                      }
                      fromWalletId = value;
                      if (fromWalletId == toWalletId) {
                        final firstAvailable = wallets.firstWhere(
                          (wallet) => wallet.id != fromWalletId,
                          orElse: () => wallets.last,
                        );
                        toWalletId = firstAvailable.id;
                      }
                    }),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: toWalletId,
                    decoration: const InputDecoration(labelText: 'Қай әмиянға'),
                    items: toItems
                        .map(
                          (wallet) => DropdownMenuItem<String>(
                            value: wallet.id,
                            child: Text(wallet.name),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setSheetState(() => toWalletId = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Күні'),
                    subtitle: Text(KzFormatters.dateLabel(transferDate)),
                    trailing: IconButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: transferDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                          locale: const Locale('kk', 'KZ'),
                        );
                        if (picked != null) {
                          setSheetState(() => transferDate = picked);
                        }
                      },
                      icon: const Icon(
                        Icons.calendar_month_rounded,
                        color: Color(0xFF3E86FF),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Түсініктеме (міндетті емес)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                              final amount = double.tryParse(
                                amountController.text.trim().replaceAll(
                                  ',',
                                  '.',
                                ),
                              );
                              if (amount == null || amount <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Соманы дұрыс енгізіңіз.'),
                                  ),
                                );
                                return;
                              }
                              if (fromWalletId == toWalletId) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Екі түрлі әмиянды таңдаңыз.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              setSheetState(() => saving = true);
                              await ref
                                  .read(transactionsProvider.notifier)
                                  .transfer(
                                    fromWalletId: fromWalletId,
                                    toWalletId: toWalletId,
                                    amount: amount,
                                    note: noteController.text.trim(),
                                    date: transferDate,
                                  );
                              if (!context.mounted) {
                                return;
                              }
                              Navigator.of(context).pop();
                            },
                      child: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Сақтау'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  amountController.dispose();
  noteController.dispose();
}

String _resolveFromWalletId(
  List<FinanceWallet> wallets,
  String? initialFromWalletId,
) {
  if (initialFromWalletId != null &&
      wallets.any((wallet) => wallet.id == initialFromWalletId)) {
    return initialFromWalletId;
  }
  return wallets.first.id;
}

String _resolveToWalletId(
  List<FinanceWallet> wallets,
  String fromWalletId,
  String? initialToWalletId,
) {
  if (initialToWalletId != null &&
      initialToWalletId != fromWalletId &&
      wallets.any((wallet) => wallet.id == initialToWalletId)) {
    return initialToWalletId;
  }
  final fallback = wallets.firstWhere(
    (wallet) => wallet.id != fromWalletId,
    orElse: () => wallets.last,
  );
  return fallback.id;
}
