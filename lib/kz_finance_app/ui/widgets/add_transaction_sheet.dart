import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/wallet_model.dart';
import '../../providers/finance_providers.dart';
import '../../theme/formatters.dart';
import 'create_item_sheet.dart';
import 'finance_icon.dart';

Future<void> showAddTransactionSheet(
  BuildContext context,
  WidgetRef ref, {
  FinanceTransactionType initialType = FinanceTransactionType.expense,
  String? initialWalletId,
  String? initialCategoryId,
  String? initialTitle,
  FinanceTransaction? editingTransaction,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xFF1A1D24),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _AddTransactionSheet(
      initialType: initialType,
      initialWalletId: initialWalletId,
      initialCategoryId: initialCategoryId,
      initialTitle: initialTitle,
      editingTransaction: editingTransaction,
    ),
  );
}

class _IncomeCategoryPreset {
  const _IncomeCategoryPreset({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
}

class _AddTransactionSheet extends ConsumerStatefulWidget {
  const _AddTransactionSheet({
    required this.initialType,
    this.initialWalletId,
    this.initialCategoryId,
    this.initialTitle,
    this.editingTransaction,
  });

  final FinanceTransactionType initialType;
  final String? initialWalletId;
  final String? initialCategoryId;
  final String? initialTitle;
  final FinanceTransaction? editingTransaction;

  @override
  ConsumerState<_AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<_AddTransactionSheet> {
  static const List<_IncomeCategoryPreset> _incomeCategories = [
    _IncomeCategoryPreset(
      id: 'salary',
      name: 'Жалақы',
      icon: Icons.savings_rounded,
      color: Color(0xFF95D14A),
    ),
    _IncomeCategoryPreset(
      id: 'bonus',
      name: 'Бонус',
      icon: Icons.emoji_events_rounded,
      color: Color(0xFF63B6F1),
    ),
    _IncomeCategoryPreset(
      id: 'gift',
      name: 'Сыйлық',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFFB47CF2),
    ),
    _IncomeCategoryPreset(
      id: 'other_income',
      name: 'Басқа түсім',
      icon: Icons.add_chart_rounded,
      color: Color(0xFF4D86F0),
    ),
  ];

  final _noteController = TextEditingController();

  late FinanceTransactionType _type;
  DateTime _selectedDate = DateTime.now();
  String _amountInput = '0';
  String? _walletId;
  String? _categoryId;
  String? _subCategory;
  bool _saving = false;
  bool _showKeypad = true;

  @override
  void initState() {
    super.initState();
    final editing = widget.editingTransaction;
    if (editing != null) {
      _type = editing.type;
      _selectedDate = editing.date;
      _walletId = editing.walletId;
      _categoryId = editing.categoryId;
      _amountInput = _formatAmountInput(editing.amount);
      _noteController.text = editing.note;
      return;
    }

    _type = widget.initialType;
    final wallets = ref.read(walletsProvider);
    if (widget.initialWalletId != null &&
        wallets.any((wallet) => wallet.id == widget.initialWalletId)) {
      _walletId = widget.initialWalletId;
    } else if (wallets.isNotEmpty) {
      _walletId = wallets.first.id;
    }
    _syncCategory();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _syncCategory() {
    if (_type == FinanceTransactionType.income) {
      final initId = widget.initialCategoryId;
      if (initId != null &&
          _incomeCategories.any((category) => category.id == initId)) {
        _categoryId = initId;
      } else {
        _categoryId = _incomeCategories.first.id;
      }
      return;
    }

    final categories = ref.read(categoriesProvider);
    if (categories.isEmpty) {
      _categoryId = null;
      return;
    }

    if (widget.initialCategoryId != null &&
        categories.any((category) => category.id == widget.initialCategoryId)) {
      _categoryId = widget.initialCategoryId;
      return;
    }

    final selected = categories.firstWhere(
      (category) => category.selected,
      orElse: () => categories.first,
    );
    _categoryId = selected.id;
  }

  String _formatAmountInput(double value) {
    if (value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  FinanceWallet? _selectedWallet(List<FinanceWallet> wallets) {
    if (_walletId == null) {
      return wallets.isNotEmpty ? wallets.first : null;
    }
    for (final wallet in wallets) {
      if (wallet.id == _walletId) {
        return wallet;
      }
    }
    return wallets.isNotEmpty ? wallets.first : null;
  }

  FinanceCategory? _selectedExpenseCategory(List<FinanceCategory> categories) {
    if (_categoryId == null) {
      return categories.isNotEmpty ? categories.first : null;
    }
    for (final category in categories) {
      if (category.id == _categoryId) {
        return category;
      }
    }
    return categories.isNotEmpty ? categories.first : null;
  }

  _IncomeCategoryPreset _selectedIncomeCategory() {
    for (final category in _incomeCategories) {
      if (category.id == _categoryId) {
        return category;
      }
    }
    return _incomeCategories.first;
  }

  void _onKeypadTap(String key) {
    if (key == 'Жабу') {
      setState(() => _showKeypad = false);
      return;
    }

    if (key == 'C') {
      setState(() => _amountInput = '0');
      return;
    }

    if (key == '⌫') {
      setState(() {
        if (_amountInput.length <= 1) {
          _amountInput = '0';
        } else {
          _amountInput = _amountInput.substring(0, _amountInput.length - 1);
        }
      });
      return;
    }

    if (key == '.') {
      if (_amountInput.contains('.')) {
        return;
      }
      setState(() => _amountInput = '$_amountInput.');
      return;
    }

    if (key == '=' || key == '÷' || key == '×' || key == '+' || key == '-') {
      return;
    }

    setState(() {
      if (_amountInput == '0') {
        _amountInput = key;
      } else if (_amountInput.length < 14) {
        _amountInput = '$_amountInput$key';
      }
    });
  }

  Future<void> _pickWallet(List<FinanceWallet> wallets) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A1D24),
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final wallet in wallets)
                  _PickerCircleTile(
                    label: wallet.name,
                    color: Color(wallet.colorValue),
                    icon: walletIcon(wallet.iconKey),
                    selected: wallet.id == _walletId,
                    onTap: () => Navigator.of(context).pop(wallet.id),
                  ),
                _PickerCircleTile(
                  label: 'Қосу',
                  color: const Color(0xFF2A2D34),
                  icon: Icons.add_rounded,
                  selected: false,
                  onTap: () async {
                    Navigator.of(context).pop();
                    await _showAddWalletDialog();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null && mounted) {
      setState(() => _walletId = selected);
    }
  }

  Future<void> _pickCategory(List<FinanceCategory> categories) async {
    if (_type == FinanceTransactionType.income) {
      final selected = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: const Color(0xFF1A1D24),
        showDragHandle: true,
        builder: (context) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final incomeCategory in _incomeCategories)
                    _PickerCircleTile(
                      label: incomeCategory.name,
                      color: incomeCategory.color,
                      icon: incomeCategory.icon,
                      selected: _categoryId == incomeCategory.id,
                      onTap: () => Navigator.of(context).pop(incomeCategory.id),
                    ),
                ],
              ),
            ),
          );
        },
      );

      if (selected != null && mounted) {
        setState(() => _categoryId = selected);
      }
      return;
    }

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A1D24),
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final category in categories)
                  _PickerCircleTile(
                    label: category.name,
                    color: Color(category.colorValue),
                    icon: categoryIcon(category.iconKey),
                    selected: _categoryId == category.id,
                    onTap: () => Navigator.of(context).pop(category.id),
                  ),
                _PickerCircleTile(
                  label: 'Қосу',
                  color: const Color(0xFF2A2D34),
                  icon: Icons.add_rounded,
                  selected: false,
                  onTap: () async {
                    Navigator.of(context).pop();
                    await _showAddCategoryDialog();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null && mounted) {
      setState(() => _categoryId = selected);
    }
  }

  Future<void> _showAddWalletDialog() async {
    final payload = await showCreateWalletSheet(context);
    if (payload == null) {
      return;
    }

    await ref
        .read(walletsProvider.notifier)
        .addWalletCustom(
          name: payload.name,
          iconKey: payload.iconKey,
          colorValue: payload.colorValue,
        );

    final wallets = ref.read(walletsProvider);
    if (wallets.isNotEmpty && mounted) {
      setState(() => _walletId = wallets.last.id);
    }
  }

  Future<void> _showAddCategoryDialog() async {
    final payload = await showCreateCategorySheet(context);
    if (payload == null) {
      return;
    }

    await ref
        .read(categoriesProvider.notifier)
        .addCategoryCustom(
          name: payload.name,
          iconKey: payload.iconKey,
          colorValue: payload.colorValue,
          subCategories: payload.subCategories,
        );

    final categories = ref.read(categoriesProvider);
    if (categories.isNotEmpty && mounted) {
      setState(() => _categoryId = categories.last.id);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('kk', 'KZ'),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _addSubCategory() async {
    final controller = TextEditingController(text: _subCategory ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ішкі санат'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Атауын енгізіңіз'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Болдырмау'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Сақтау'),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }
    setState(
      () => _subCategory = (value == null || value.isEmpty) ? null : value,
    );
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }

    final wallets = ref.read(walletsProvider);
    final categories = ref.read(categoriesProvider);
    final selectedWallet = _selectedWallet(wallets);
    if (selectedWallet == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Әуелі әмиян қосыңыз.')));
      return;
    }
    if (_type == FinanceTransactionType.expense && categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Әуелі шығыс санатын қосыңыз.')),
      );
      return;
    }

    final amount = double.tryParse(_amountInput.replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Соманы дұрыс енгізіңіз.')));
      return;
    }
    if (_categoryId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Санатты таңдаңыз.')));
      return;
    }

    final selectedExpense = _selectedExpenseCategory(categories);
    final selectedIncome = _selectedIncomeCategory();
    final baseTitle =
        widget.initialTitle ??
        (_type == FinanceTransactionType.income
            ? selectedIncome.name
            : (selectedExpense?.name ?? 'Шығыс'));
    final title = _subCategory == null || _subCategory!.trim().isEmpty
        ? baseTitle
        : '$baseTitle · ${_subCategory!.trim()}';

    setState(() => _saving = true);
    try {
      final notifier = ref.read(transactionsProvider.notifier);
      final editing = widget.editingTransaction;
      if (editing != null) {
        await notifier.update(
          editing.copyWith(
            title: title,
            amount: amount,
            type: _type,
            walletId: selectedWallet.id,
            categoryId: _categoryId!,
            note: _noteController.text.trim(),
            date: _selectedDate,
          ),
        );
      } else {
        await notifier.add(
          title: title,
          amount: amount,
          type: _type,
          walletId: selectedWallet.id,
          categoryId: _categoryId!,
          note: _noteController.text.trim(),
          date: _selectedDate,
        );
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Операция сақталмады: $e')));
      return;
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final wallets = ref.watch(walletsProvider);
    final categories = ref.watch(categoriesProvider);

    final selectedWallet = _selectedWallet(wallets);
    if (selectedWallet != null && _walletId == null) {
      _walletId = selectedWallet.id;
    }
    if (_type == FinanceTransactionType.income &&
        !_incomeCategories.any((category) => category.id == _categoryId)) {
      _categoryId = _incomeCategories.first.id;
    }
    if (_type == FinanceTransactionType.expense &&
        categories.isNotEmpty &&
        !categories.any((category) => category.id == _categoryId)) {
      _categoryId = categories.first.id;
    }

    final selectedExpense = _selectedExpenseCategory(categories);
    final selectedIncome = _selectedIncomeCategory();
    final categoryName = _type == FinanceTransactionType.income
        ? selectedIncome.name
        : (selectedExpense?.name ?? 'Санатты таңдаңыз');
    final categoryIconData = _type == FinanceTransactionType.income
        ? selectedIncome.icon
        : (selectedExpense == null
              ? Icons.help_outline_rounded
              : categoryIcon(selectedExpense.iconKey));
    final categoryColor = _type == FinanceTransactionType.income
        ? selectedIncome.color
        : (selectedExpense == null
              ? const Color(0xFF181B22)
              : Color(selectedExpense.colorValue));

    final amountText = '${_amountInput.replaceAll('.', ',')} ₸';

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.92,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  Row(
                    children: [
                      const Spacer(),
                      Text(
                        widget.editingTransaction == null
                            ? (_type == FinanceTransactionType.income
                                  ? 'Түсім'
                                  : 'Шығыс')
                            : 'Операцияны өңдеу',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF3E86FF),
                          size: 34,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Center(
                    child: Text(
                      'Сома',
                      style: TextStyle(
                        color: Color(0xFF9CA2AF),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  GestureDetector(
                    onTap: () => setState(() => _showKeypad = true),
                    child: Center(
                      child: Text(
                        amountText,
                        style: const TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _SheetCircleBlock(
                          title: 'Әмиян',
                          label: selectedWallet?.name ?? 'Әмиян таңдаңыз',
                          amount: selectedWallet == null
                              ? '0 ₸'
                              : KzFormatters.money(selectedWallet.balance),
                          color: selectedWallet == null
                              ? const Color(0xFF181B22)
                              : Color(selectedWallet.colorValue),
                          icon: selectedWallet == null
                              ? Icons.help_outline_rounded
                              : walletIcon(selectedWallet.iconKey),
                          onTap: () => _pickWallet(wallets),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: Icon(
                          _type == FinanceTransactionType.income
                              ? Icons.keyboard_double_arrow_left_rounded
                              : Icons.keyboard_double_arrow_right_rounded,
                          color: const Color(0xFFA2A8B4),
                          size: 44,
                        ),
                      ),
                      Expanded(
                        child: _SheetCircleBlock(
                          title: 'Санат',
                          label: categoryName,
                          amount: '',
                          color: categoryColor,
                          icon: categoryIconData,
                          onTap: () => _pickCategory(categories),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Ішкі санат',
                    style: TextStyle(
                      color: Color(0xFF9CA2AF),
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _SubcategoryTile(
                        icon: Icons.question_mark_rounded,
                        label: _subCategory == null ? 'жоқ' : _subCategory!,
                        onTap: () => setState(() => _subCategory = null),
                      ),
                      const SizedBox(width: 12),
                      _SubcategoryTile(
                        icon: Icons.add_rounded,
                        label: 'Қосу',
                        onTap: _addSubCategory,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Күні',
                    style: TextStyle(
                      color: Color(0xFF9CA2AF),
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _pickDate,
                        icon: const Icon(
                          Icons.calendar_month_rounded,
                          color: Color(0xFF3E86FF),
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Row(
                          children: [
                            for (final date in _recentDates()) ...[
                              Expanded(
                                child: _DateChip(
                                  date: date,
                                  selected: _isSameDay(date, _selectedDate),
                                  onTap: () =>
                                      setState(() => _selectedDate = date),
                                ),
                              ),
                              if (date != _recentDates().last)
                                const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Түсініктеме (міндетті емес)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              widget.editingTransaction == null
                                  ? 'Сақтау'
                                  : 'Жаңарту',
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showKeypad) _AmountKeypad(onTap: _onKeypadTap),
        ],
      ),
    );
  }

  List<DateTime> _recentDates() {
    final now = DateTime.now();
    return [
      DateTime(now.year, now.month, now.day - 3),
      DateTime(now.year, now.month, now.day - 2),
      DateTime(now.year, now.month, now.day - 1),
      DateTime(now.year, now.month, now.day),
    ];
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _SheetCircleBlock extends StatelessWidget {
  const _SheetCircleBlock({
    required this.title,
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String label;
  final String amount;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF9CA2AF),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 18),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 58),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          amount,
          style: const TextStyle(
            color: Color(0xFFB7BDC9),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PickerCircleTile extends StatelessWidget {
  const _PickerCircleTile({
    required this.label,
    required this.color,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 88,
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF9CA2AF),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: selected
                    ? Border.all(color: Colors.white, width: 2)
                    : null,
              ),
              child: Icon(icon, color: Colors.white, size: 34),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubcategoryTile extends StatelessWidget {
  const _SubcategoryTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 74,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFF181B22),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 42),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFB9BFCC),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = _daySubtitle(date);
    final borderColor = selected ? const Color(0xFF3E86FF) : Colors.transparent;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.6),
        ),
        child: Column(
          children: [
            Text(
              '${date.day}'.padLeft(2, '0'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            Text(
              _monthShort(date.month),
              style: const TextStyle(
                color: Color(0xFFB6BBC7),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: selected
                    ? const Color(0xFF3E86FF)
                    : const Color(0xFF8A90A0),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _monthShort(int month) {
    const values = [
      'қаң',
      'ақп',
      'нау',
      'сәу',
      'мам',
      'мау',
      'шіл',
      'там',
      'қыр',
      'қаз',
      'қар',
      'жел',
    ];
    return values[month - 1];
  }

  String _daySubtitle(DateTime date) {
    final now = DateTime.now();
    final same = DateTime(now.year, now.month, now.day);
    final value = DateTime(date.year, date.month, date.day);
    if (value == same) {
      return 'Бүгін';
    }
    if (value == same.subtract(const Duration(days: 1))) {
      return 'Кеше';
    }
    return '';
  }
}

class _AmountKeypad extends StatelessWidget {
  const _AmountKeypad({required this.onTap});

  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    const keys = [
      'C',
      '⌫',
      '÷',
      '×',
      '1',
      '2',
      '3',
      '-',
      '4',
      '5',
      '6',
      '+',
      '7',
      '8',
      '9',
      '=',
      '.',
      '0',
      '',
      'Жабу',
    ];

    return Container(
      height: 320,
      decoration: const BoxDecoration(
        color: Color(0xFF15181F),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: keys.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 1.12,
        ),
        itemBuilder: (context, index) {
          final key = keys[index];
          if (key.isEmpty) {
            return const SizedBox.shrink();
          }

          final isAction = key == 'C' || key == '⌫' || key == 'Жабу';
          final isMath =
              key == '÷' ||
              key == '×' ||
              key == '-' ||
              key == '+' ||
              key == '=';

          return InkWell(
            onTap: () => onTap(key),
            child: Center(
              child: Text(
                key,
                style: TextStyle(
                  color: isAction || isMath
                      ? const Color(0xFF3E86FF)
                      : const Color(0xFF9EA4B2),
                  fontSize: key == 'Жабу' ? 20 : 24,
                  fontWeight: key == 'Жабу' ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
