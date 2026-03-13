import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/category_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/wallet_model.dart';
import '../../../providers/finance_providers.dart';
import '../../../theme/formatters.dart';
import '../finance_detail_screen.dart';
import '../../widgets/add_transaction_sheet.dart';
import '../../widgets/create_item_sheet.dart';
import '../../widgets/finance_icon.dart';
import '../../widgets/transfer_sheet.dart';

class DashboardTabScreen extends ConsumerStatefulWidget {
  const DashboardTabScreen({super.key});

  @override
  ConsumerState<DashboardTabScreen> createState() => _DashboardTabScreenState();
}

class _DashboardTabScreenState extends ConsumerState<DashboardTabScreen> {
  final GlobalKey _incomeCircleKey = GlobalKey();
  final GlobalKey _walletCircleKey = GlobalKey();
  final GlobalKey _expenseCircleKey = GlobalKey();

  bool _incomeVisible = true;
  bool _isDragging = false;
  Set<String> _selectedWalletIds = <String>{};
  Set<String> _selectedCategoryIds = <String>{};

  int? _coachStep;

  @override
  void initState() {
    super.initState();
    final wallets = ref.read(walletsProvider);
    final categories = ref.read(categoriesProvider);
    _selectedWalletIds = wallets.map((wallet) => wallet.id).toSet();
    _selectedCategoryIds = categories.map((category) => category.id).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final wallets = ref.watch(walletsProvider);
    final categories = ref.watch(categoriesProvider);
    final settings = ref.watch(settingsProvider);
    final transactions = ref.watch(transactionsProvider);

    _syncFilters(wallets, categories);

    final activeCategories = categories.where((c) => c.selected).toList();
    final categoriesPool = activeCategories.isNotEmpty
        ? activeCategories
        : categories;

    final walletById = {for (final wallet in wallets) wallet.id: wallet};
    final filteredWallets = _selectedWalletIds
        .map((id) => walletById[id])
        .whereType<FinanceWallet>()
        .toList(growable: false);

    final categoryById = {
      for (final category in categoriesPool) category.id: category,
    };
    final filteredCategories = _selectedCategoryIds
        .map((id) => categoryById[id])
        .whereType<FinanceCategory>()
        .toList(growable: false);

    final visibleWallets = filteredWallets;
    final visibleCategories = filteredCategories;

    final expensesByCategory = <String, double>{};
    for (final tx in transactions) {
      if (tx.type != FinanceTransactionType.expense) {
        continue;
      }
      expensesByCategory.update(
        tx.categoryId,
        (value) => value + tx.amount,
        ifAbsent: () => tx.amount,
      );
    }

    final totalIncome = _incomeVisible ? ref.watch(totalIncomeProvider) : 0.0;

    final totalExpense = transactions
        .where(
          (tx) =>
              tx.type == FinanceTransactionType.expense &&
              _selectedCategoryIds.contains(tx.categoryId),
        )
        .fold<double>(0, (sum, tx) => sum + tx.amount);

    final totalWalletBalance = filteredWallets.fold<double>(
      0,
      (sum, wallet) => sum + wallet.balance,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: _isDragging
                  ? const NeverScrollableScrollPhysics()
                  : const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => _showHelpMenu(
                          wallets: wallets,
                          categories: categoriesPool,
                        ),
                        icon: const Icon(
                          Icons.help_outline_rounded,
                          color: Color(0xFF3E86FF),
                          size: 30,
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF3E86FF),
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Q',
                          style: TextStyle(
                            color: Color(0xFF3E86FF),
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _monthLabel(DateTime.now()),
                        style: const TextStyle(
                          color: Color(0xFFD3D5DB),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: Color(0xFFD3D5DB),
                        size: 28,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => _showPanelFilterSheet(
                          context,
                          wallets,
                          categoriesPool,
                        ),
                        icon: const Icon(
                          Icons.more_horiz_rounded,
                          color: Color(0xFF3E86FF),
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _SectionHeader(
                    title: 'Түсімдер',
                    amount: KzFormatters.money(totalIncome),
                    suffixIcon: Icons.filter_list_rounded,
                  ),
                  _DashboardSectionCard(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_incomeVisible)
                          LongPressDraggable<_DashboardDragData>(
                            data: const _DashboardDragData(
                              type: _DashboardDragType.income,
                            ),
                            delay: const Duration(milliseconds: 120),
                            hapticFeedbackOnStart: true,
                            onDragStarted: () =>
                                setState(() => _isDragging = true),
                            onDragEnd: (_) =>
                                setState(() => _isDragging = false),
                            feedback: const _DragFeedbackCircle(
                              color: Color(0xFF95D14A),
                              icon: Icons.attach_money_rounded,
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.42,
                              child: _CircleFinanceItem(
                                label: 'Жалақы',
                                amount: KzFormatters.money(totalIncome),
                                color: const Color(0xFF95D14A),
                                icon: Icons.attach_money_rounded,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const FinanceDetailScreen(
                                        mode: FinanceDetailMode.income,
                                        title: 'Жалақы',
                                        categoryId: 'salary',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            child: _CircleFinanceItem(
                              key: _incomeCircleKey,
                              label: 'Жалақы',
                              amount: KzFormatters.money(totalIncome),
                              color: const Color(0xFF95D14A),
                              icon: Icons.attach_money_rounded,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const FinanceDetailScreen(
                                      mode: FinanceDetailMode.income,
                                      title: 'Жалақы',
                                      categoryId: 'salary',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        if (_incomeVisible) const SizedBox(width: 16),
                        _AddCircleButton(
                          onTap: () {
                            if (!_incomeVisible) {
                              setState(() => _incomeVisible = true);
                              return;
                            }
                            showAddTransactionSheet(
                              context,
                              ref,
                              initialType: FinanceTransactionType.income,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SectionHeader(
                    title: 'Әмияндар',
                    amount: KzFormatters.money(totalWalletBalance),
                  ),
                  _DashboardSectionCard(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < visibleWallets.length; i++) ...[
                          Builder(
                            builder: (context) {
                              final wallet = visibleWallets[i];
                              return DragTarget<_DashboardDragData>(
                                onWillAcceptWithDetails: (details) =>
                                    details.data.type ==
                                        _DashboardDragType.income ||
                                    (details.data.type ==
                                            _DashboardDragType.wallet &&
                                        details.data.walletId != wallet.id),
                                onAcceptWithDetails: (details) {
                                  if (details.data.type ==
                                      _DashboardDragType.income) {
                                    _openIncomeForWallet(wallet);
                                    return;
                                  }
                                  final fromWalletId = details.data.walletId;
                                  if (fromWalletId == null ||
                                      fromWalletId == wallet.id) {
                                    return;
                                  }
                                  _openWalletToWalletTransfer(
                                    fromWalletId: fromWalletId,
                                    toWalletId: wallet.id,
                                  );
                                },
                                builder: (context, candidates, _) {
                                  final highlighted = candidates.isNotEmpty;
                                  return LongPressDraggable<_DashboardDragData>(
                                    data: _DashboardDragData(
                                      type: _DashboardDragType.wallet,
                                      walletId: wallet.id,
                                    ),
                                    delay: const Duration(milliseconds: 120),
                                    hapticFeedbackOnStart: true,
                                    onDragStarted: () =>
                                        setState(() => _isDragging = true),
                                    onDragEnd: (_) =>
                                        setState(() => _isDragging = false),
                                    feedback: _DragFeedbackCircle(
                                      color: Color(wallet.colorValue),
                                      icon: walletIcon(wallet.iconKey),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.45,
                                      child: _CircleFinanceItem(
                                        label: wallet.name,
                                        amount: KzFormatters.money(
                                          wallet.balance,
                                        ),
                                        color: Color(wallet.colorValue),
                                        icon: walletIcon(wallet.iconKey),
                                        highlighted: highlighted,
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  FinanceDetailScreen(
                                                    mode: FinanceDetailMode
                                                        .wallet,
                                                    title: wallet.name,
                                                    walletId: wallet.id,
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    child: _CircleFinanceItem(
                                      key: i == 0 ? _walletCircleKey : null,
                                      label: wallet.name,
                                      amount: KzFormatters.money(
                                        wallet.balance,
                                      ),
                                      color: Color(wallet.colorValue),
                                      icon: walletIcon(wallet.iconKey),
                                      highlighted: highlighted,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => FinanceDetailScreen(
                                              mode: FinanceDetailMode.wallet,
                                              title: wallet.name,
                                              walletId: wallet.id,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(width: 14),
                        ],
                        _AddCircleButton(
                          onTap: () => _showCreateWalletSheet(context, ref),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SectionHeader(
                    title: 'Шығыстар',
                    amount: KzFormatters.money(totalExpense),
                    suffixIcon: Icons.filter_list_rounded,
                  ),
                  _DashboardSectionCard(
                    minHeight: 150,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < visibleCategories.length; i++) ...[
                          Builder(
                            builder: (context) {
                              final category = visibleCategories[i];
                              return DragTarget<_DashboardDragData>(
                                onWillAcceptWithDetails: (details) =>
                                    details.data.type ==
                                        _DashboardDragType.wallet &&
                                    details.data.walletId != null,
                                onAcceptWithDetails: (details) {
                                  final walletId = details.data.walletId;
                                  if (walletId == null) {
                                    return;
                                  }
                                  _openExpenseForWalletAndCategory(
                                    walletId: walletId,
                                    category: category,
                                  );
                                },
                                builder: (context, candidates, _) {
                                  final highlighted = candidates.isNotEmpty;
                                  return _CircleFinanceItem(
                                    key: i == 0 ? _expenseCircleKey : null,
                                    label: category.name,
                                    amount: KzFormatters.money(
                                      expensesByCategory[category.id] ?? 0,
                                    ),
                                    color: Color(category.colorValue),
                                    icon: categoryIcon(category.iconKey),
                                    highlighted: highlighted,
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => FinanceDetailScreen(
                                            mode: FinanceDetailMode.expense,
                                            title: category.name,
                                            categoryId: category.id,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(width: 14),
                        ],
                        _AddCircleButton(
                          onTap: () => _showCreateCategorySheet(context, ref),
                        ),
                      ],
                    ),
                  ),
                  if (settings.debtsEnabled) ...[
                    const SizedBox(height: 12),
                    _SectionHeader(
                      title: 'Қарыздар',
                      amount: KzFormatters.money(0),
                    ),
                    _DashboardSectionCard(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _CircleFinanceItem(
                            label: 'Қарыздар',
                            amount: '0 ₸',
                            color: Color(0xFF4F525A),
                            icon: Icons.receipt_long_rounded,
                          ),
                          const SizedBox(width: 14),
                          _AddCircleButton(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Қарыз операциялары жақын арада қосылады.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(
                    height: math.max(MediaQuery.of(context).padding.bottom, 12),
                  ),
                ],
              ),
            ),
            if (_coachStep != null)
              _CoachOverlay(
                step: _coachStep!,
                onNext: _nextCoach,
                incomeKey: _incomeCircleKey,
                walletKey: _walletCircleKey,
                expenseKey: _expenseCircleKey,
              ),
          ],
        ),
      ),
    );
  }

  void _syncFilters(
    List<FinanceWallet> wallets,
    List<FinanceCategory> categories,
  ) {
    final walletIds = wallets.map((wallet) => wallet.id).toSet();
    final categoryIds = categories.map((category) => category.id).toSet();

    _selectedWalletIds = {..._selectedWalletIds.where(walletIds.contains)};

    _selectedCategoryIds = {
      ..._selectedCategoryIds.where(categoryIds.contains),
    };
  }

  void _nextCoach() {
    if (_coachStep == null) {
      return;
    }

    if (_coachStep! >= 4) {
      setState(() => _coachStep = null);
      return;
    }

    setState(() => _coachStep = _coachStep! + 1);
  }

  Future<void> _openIncomeForWallet(FinanceWallet wallet) async {
    await showAddTransactionSheet(
      context,
      ref,
      initialType: FinanceTransactionType.income,
      initialWalletId: wallet.id,
      initialCategoryId: 'salary',
      initialTitle: 'Жалақы',
    );
  }

  Future<void> _openExpenseForWalletAndCategory({
    required String walletId,
    required FinanceCategory category,
  }) async {
    await showAddTransactionSheet(
      context,
      ref,
      initialType: FinanceTransactionType.expense,
      initialWalletId: walletId,
      initialCategoryId: category.id,
      initialTitle: category.name,
    );
  }

  Future<void> _openWalletToWalletTransfer({
    required String fromWalletId,
    required String toWalletId,
  }) async {
    await showTransferSheet(
      context,
      ref,
      initialFromWalletId: fromWalletId,
      initialToWalletId: toWalletId,
    );
  }

  Future<void> _showHelpMenu({
    required List<FinanceWallet> wallets,
    required List<FinanceCategory> categories,
  }) async {
    final action = await showModalBottomSheet<_HelpAction>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.of(context).viewPadding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF20242D),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    _HelpMenuTile(
                      label: 'Басқару көмегі',
                      onTap: () => Navigator.of(context).pop(_HelpAction.help),
                    ),
                    _divider(),
                    _HelpMenuTile(
                      label: 'Бюджет баптауы',
                      onTap: () =>
                          Navigator.of(context).pop(_HelpAction.budget),
                    ),
                    _divider(),
                    _HelpMenuTile(
                      label: 'Бас бет баптауы',
                      onTap: () => Navigator.of(context).pop(_HelpAction.panel),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF20242D),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _HelpMenuTile(
                  label: 'Болдырмау',
                  onTap: () => Navigator.of(context).pop(),
                  isCancel: true,
                ),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted || action == null) {
      return;
    }

    switch (action) {
      case _HelpAction.help:
        setState(() => _coachStep = 0);
      case _HelpAction.budget:
        _showBudgetSettings();
      case _HelpAction.panel:
        _showPanelFilterSheet(context, wallets, categories);
    }
  }

  Future<void> _showBudgetSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF191D24),
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            16 + MediaQuery.of(context).viewPadding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Бюджет баптауы',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2D34),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  '«Бюджет» бөлімінде шек орнатыңыз.\nБас бетте ағымдағы сомалар көрсетіледі.',
                  style: TextStyle(fontSize: 16, height: 1.3),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Түсінікті'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showPanelFilterSheet(
    BuildContext context,
    List<FinanceWallet> wallets,
    List<FinanceCategory> categories,
  ) async {
    bool incomeVisible = _incomeVisible;
    Set<String> walletSelection = {..._selectedWalletIds};
    Set<String> categorySelection = {..._selectedCategoryIds};

    final result = await showModalBottomSheet<_FilterState>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF181C23),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final incomeCount = incomeVisible ? 1 : 0;
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  0,
                  10,
                  0,
                  12 + MediaQuery.of(context).viewPadding.bottom,
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.86,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            const Spacer(),
                            const Text(
                              'Сүзгі',
                              style: TextStyle(
                                fontSize: 42 * 0.65,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Color(0xFF3E86FF),
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 0),
                          children: [
                            _FilterSectionHeader(
                              title: 'Түсімдер',
                              countLabel: '$incomeCount / 1',
                              onClear: () =>
                                  setModalState(() => incomeVisible = false),
                            ),
                            _FilterCard(
                              child: _FilterCircleOption(
                                label: 'Жалақы',
                                selected: incomeVisible,
                                color: const Color(0xFF95D14A),
                                icon: Icons.attach_money_rounded,
                                onTap: () => setModalState(
                                  () => incomeVisible = !incomeVisible,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _FilterSectionHeader(
                              title: 'Әмияндар',
                              countLabel:
                                  '${walletSelection.length} / ${wallets.length}',
                              onClear: () =>
                                  setModalState(() => walletSelection.clear()),
                            ),
                            _FilterCard(
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 10,
                                children: wallets
                                    .map(
                                      (wallet) => _FilterCircleOption(
                                        label: wallet.name,
                                        selected: walletSelection.contains(
                                          wallet.id,
                                        ),
                                        color: Color(wallet.colorValue),
                                        icon: walletIcon(wallet.iconKey),
                                        onTap: () => setModalState(() {
                                          if (walletSelection.contains(
                                            wallet.id,
                                          )) {
                                            walletSelection.remove(wallet.id);
                                          } else {
                                            walletSelection.add(wallet.id);
                                          }
                                        }),
                                      ),
                                    )
                                    .toList(growable: false),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _FilterSectionHeader(
                              title: 'Шығыстар',
                              countLabel:
                                  '${categorySelection.length} / ${categories.length}',
                              onClear: () => setModalState(
                                () => categorySelection.clear(),
                              ),
                            ),
                            _FilterCard(
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 10,
                                children: categories
                                    .take(4)
                                    .map(
                                      (category) => _FilterCircleOption(
                                        label: category.name,
                                        selected: categorySelection.contains(
                                          category.id,
                                        ),
                                        color: Color(category.colorValue),
                                        icon: categoryIcon(category.iconKey),
                                        onTap: () => setModalState(() {
                                          if (categorySelection.contains(
                                            category.id,
                                          )) {
                                            categorySelection.remove(
                                              category.id,
                                            );
                                          } else {
                                            categorySelection.add(category.id);
                                          }
                                        }),
                                      ),
                                    )
                                    .toList(growable: false),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop(
                                _FilterState(
                                  incomeVisible: incomeVisible,
                                  walletIds: walletSelection,
                                  categoryIds: categorySelection,
                                ),
                              );
                            },
                            child: const Text('Сүзгіні қолдану'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      _incomeVisible = result.incomeVisible;
      _selectedWalletIds = result.walletIds;
      _selectedCategoryIds = result.categoryIds;
    });
  }

  Future<void> _showCreateWalletSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final payload = await showCreateWalletSheet(context);
    if (payload == null) {
      return;
    }

    final createdId = await ref
        .read(walletsProvider.notifier)
        .addWalletCustom(
          name: payload.name,
          iconKey: payload.iconKey,
          colorValue: payload.colorValue,
        );
    if (!context.mounted) {
      return;
    }

    if (createdId != null && mounted) {
      setState(() {
        _selectedWalletIds = {..._selectedWalletIds, createdId};
      });
    }
  }

  Future<void> _showCreateCategorySheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final payload = await showCreateCategorySheet(context);
    if (payload == null) {
      return;
    }

    final createdId = await ref
        .read(categoriesProvider.notifier)
        .addCategoryCustom(
          name: payload.name,
          iconKey: payload.iconKey,
          colorValue: payload.colorValue,
          subCategories: payload.subCategories,
        );
    if (!context.mounted) {
      return;
    }

    if (createdId != null && mounted) {
      setState(() {
        _selectedCategoryIds = {..._selectedCategoryIds, createdId};
      });
    }
  }

  Widget _divider() => const Divider(height: 1, color: Color(0xFF3A3E47));

  String _monthLabel(DateTime now) {
    const months = [
      'ҚАҢТАР',
      'АҚПАН',
      'НАУРЫЗ',
      'СӘУІР',
      'МАМЫР',
      'МАУСЫМ',
      'ШІЛДЕ',
      'ТАМЫЗ',
      'ҚЫРКҮЙЕК',
      'ҚАЗАН',
      'ҚАРАША',
      'ЖЕЛТОҚСАН',
    ];
    return months[now.month - 1];
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.amount,
    this.suffixIcon,
  });

  final String title;
  final String amount;
  final IconData? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 8),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 8),
          if (suffixIcon != null)
            Icon(suffixIcon, size: 30, color: const Color(0xFF8A8E99)),
          const Spacer(),
          Text(
            amount,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _DashboardSectionCard extends StatelessWidget {
  const _DashboardSectionCard({required this.child, this.minHeight = 120});

  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24),
        borderRadius: BorderRadius.circular(24),
      ),
      child: ScrollConfiguration(
        behavior: const MaterialScrollBehavior().copyWith(scrollbars: false),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _CircleFinanceItem extends StatelessWidget {
  const _CircleFinanceItem({
    super.key,
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
    this.highlighted = false,
    this.onTap,
  });

  final String label;
  final String amount;
  final Color color;
  final IconData icon;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      width: 84,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF9FA5B1),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: highlighted
                  ? Border.all(color: Colors.white, width: 2)
                  : null,
            ),
            child: Icon(icon, color: Colors.white, size: 34),
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return content;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: content,
    );
  }
}

class _AddCircleButton extends StatelessWidget {
  const _AddCircleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        height: 70,
        decoration: const BoxDecoration(
          color: Color(0xFF2A2D34),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.add_rounded,
          color: Color(0xFF9FA5B1),
          size: 34,
        ),
      ),
    );
  }
}

class _HelpMenuTile extends StatelessWidget {
  const _HelpMenuTile({
    required this.label,
    required this.onTap,
    this.isCancel = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isCancel;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: double.infinity,
        height: 84,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: const Color(0xFF4D86F0),
              fontSize: isCancel ? 50 * 0.65 : 46 * 0.62,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterSectionHeader extends StatelessWidget {
  const _FilterSectionHeader({
    required this.title,
    required this.countLabel,
    required this.onClear,
  });

  final String title;
  final String countLabel;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 46 * 0.62,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF343E5A),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              countLabel,
              style: const TextStyle(
                color: Color(0xFFD7E1FF),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: onClear,
            child: const Text(
              'Барлығын өшіру',
              style: TextStyle(fontSize: 22, color: Color(0xFF3E86FF)),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterCard extends StatelessWidget {
  const _FilterCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 0),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2D34),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

class _FilterCircleOption extends StatelessWidget {
  const _FilterCircleOption({
    required this.label,
    required this.selected,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Opacity(
        opacity: selected ? 1 : 0.42,
        child: SizedBox(
          width: 84,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFB4B9C5),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.88)
                        : Colors.transparent,
                    width: 1.8,
                  ),
                ),
                child: Icon(icon, color: Colors.white, size: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _DashboardDragType { income, wallet }

class _DashboardDragData {
  const _DashboardDragData({required this.type, this.walletId});

  final _DashboardDragType type;
  final String? walletId;
}

class _DragFeedbackCircle extends StatelessWidget {
  const _DragFeedbackCircle({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 74,
        height: 74,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.96),
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black45,
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 34),
      ),
    );
  }
}

class _CoachOverlay extends StatelessWidget {
  const _CoachOverlay({
    required this.step,
    required this.onNext,
    required this.incomeKey,
    required this.walletKey,
    required this.expenseKey,
  });

  final int step;
  final VoidCallback onNext;
  final GlobalKey incomeKey;
  final GlobalKey walletKey;
  final GlobalKey expenseKey;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, _) {
          final box = context.findRenderObject() as RenderBox?;
          final income = _toLocalCenter(incomeKey, box);
          final wallet = _toLocalCenter(walletKey, box);
          final expense = _toLocalCenter(expenseKey, box);

          return Stack(
            children: [
              Container(color: Colors.black.withValues(alpha: 0.82)),
              if (step == 0)
                _CoachMessage(
                  title: 'Түсімдер',
                  subtitle: 'ағымдағы есеп кезеңі',
                  topFactor: 0.37,
                ),
              if (step == 1)
                _CoachMessage(
                  title: 'Шығыстар',
                  subtitle: 'ағымдағы есеп кезеңі',
                  topFactor: 0.37,
                ),
              if (step == 2)
                _CoachMessage(
                  title: 'Әмияндар',
                  subtitle: 'және ағымдағы «қалдық»',
                  topFactor: 0.19,
                ),
              if (step == 3)
                _CoachMessage(
                  title: 'Жаңа түсім бе?',
                  subtitle: '- «түсім» белгісін\n«әмиянға» сүйрейміз',
                  topFactor: 0.28,
                ),
              if (step == 4)
                _CoachMessage(
                  title: 'Жаңа шығыс па?',
                  subtitle: '- «әмиян» белгісін\n«шығысқа» сүйрейміз',
                  topFactor: 0.34,
                ),
              if (step == 3 && income != null && wallet != null)
                CustomPaint(
                  size: Size.infinite,
                  painter: _ArrowPainter(start: income, end: wallet),
                ),
              if (step == 4 && wallet != null && expense != null)
                CustomPaint(
                  size: Size.infinite,
                  painter: _ArrowPainter(start: wallet, end: expense),
                ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16 + MediaQuery.of(context).padding.bottom,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onNext,
                    child: const Text('Жалғастыру'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Offset? _toLocalCenter(GlobalKey key, RenderBox? overlayBox) {
    if (overlayBox == null) {
      return null;
    }
    final ctx = key.currentContext;
    if (ctx == null) {
      return null;
    }
    final render = ctx.findRenderObject();
    if (render is! RenderBox || !render.hasSize) {
      return null;
    }
    final global = render.localToGlobal(render.size.center(Offset.zero));
    return overlayBox.globalToLocal(global);
  }
}

class _CoachMessage extends StatelessWidget {
  const _CoachMessage({
    required this.title,
    required this.subtitle,
    required this.topFactor,
  });

  final String title;
  final String subtitle;
  final double topFactor;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      top: MediaQuery.of(context).size.height * topFactor,
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              height: 1.18,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.start, required this.end});

  final Offset start;
  final Offset end;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(start.dx, start.dy + 48)
      ..lineTo(end.dx, end.dy - 48);

    canvas.drawPath(path, paint);

    final tip = Offset(end.dx, end.dy - 48);
    final arrow = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - 14, tip.dy - 18)
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx + 14, tip.dy - 18);
    canvas.drawPath(arrow, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter oldDelegate) {
    return oldDelegate.start != start || oldDelegate.end != end;
  }
}

class _FilterState {
  const _FilterState({
    required this.incomeVisible,
    required this.walletIds,
    required this.categoryIds,
  });

  final bool incomeVisible;
  final Set<String> walletIds;
  final Set<String> categoryIds;
}

enum _HelpAction { help, budget, panel }
