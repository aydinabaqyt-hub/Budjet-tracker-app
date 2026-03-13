import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/settings_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/services/auth_service.dart';
import '../../../providers/finance_providers.dart';
import '../../../theme/formatters.dart';
import '../premium_screen.dart';

class SettingsTabScreen extends ConsumerStatefulWidget {
  const SettingsTabScreen({super.key});

  @override
  ConsumerState<SettingsTabScreen> createState() => _SettingsTabScreenState();
}

class _SettingsTabScreenState extends ConsumerState<SettingsTabScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Баптаулар',
                style: TextStyle(
                  fontSize: 68 * 0.72,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D24),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    _SettingsRow(title: 'Премиум', onTap: _showPremiumInfo),
                    _divider(),
                    _SettingsRow(
                      title: 'Тіркелгі',
                      subtitle: settings.hasAccount
                          ? (settings.accountSignedIn
                                ? 'Кірген: ${settings.accountEmail}'
                                : 'Тіркелгі бар, кіру қажет')
                          : 'Деректерді сақтау үшін тіркелгі ашыңыз\nжәне құрылғылар арасында синхрондаңыз',
                      subtitleColor: settings.hasAccount
                          ? const Color(0xFF91A0BF)
                          : const Color(0xFFFF5050),
                      trailing: Icon(
                        settings.accountSignedIn
                            ? Icons.verified_user_rounded
                            : Icons.lock_outline_rounded,
                        color: const Color(0xFF8A8F9B),
                        size: 40,
                      ),
                      onTap: () => _handleAccountTap(settings),
                    ),
                    _divider(),
                    _SettingsRow(
                      title: 'Профильдер',
                      subtitle: 'Есепті бөлу үшін бірнеше профиль құра аласыз',
                      onTap: _showProfilesHint,
                    ),
                    _divider(),
                    _SettingsRow(
                      title: 'Басты валюта',
                      subtitle: settings.currency,
                      trailing: const Text(
                        '₸',
                        style: TextStyle(
                          fontSize: 54 * 0.7,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: () => _pickCurrency(context),
                    ),
                    _divider(),
                    _SettingsRow(
                      title: 'Қарыздар',
                      subtitle: settings.debtsEnabled
                          ? 'қолданылады'
                          : 'қолданылмайды',
                      trailing: Switch(
                        value: settings.debtsEnabled,
                        onChanged: (value) => ref
                            .read(settingsProvider.notifier)
                            .setDebtsEnabled(value),
                      ),
                    ),
                    _divider(),
                    _SettingsRow(
                      title: 'Бас бет баптауы',
                      onTap: _showPanelSettingsHint,
                    ),
                    _divider(),
                    _SettingsRow(title: 'CSV экспорт', onTap: _showCsvHint),
                    _divider(),
                    _SettingsRow(
                      title: 'Баланс жаңарту',
                      subtitle:
                          'Операциялар өткізілсе, ағымдағы әмиян\nбалансын автоматты түзету',
                      onTap: _recalculateBalances,
                    ),
                    _divider(),
                    _SettingsRow(
                      title: 'Деректерді жою',
                      subtitle: 'Барлық деректерді тазалап, қайта бастау',
                      onTap: _clearData,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: Color(0xFF2F3340));

  Future<void> _pickCurrency(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A1D24),
      showDragHandle: true,
      builder: (context) {
        const values = [
          ('Қазақстан теңгесі (₸)', 'KZT'),
          ('АҚШ доллары (\$)', 'USD'),
          ('Еуро (€)', 'EUR'),
        ];

        return ListView(
          shrinkWrap: true,
          children: values
              .map(
                (item) => ListTile(
                  title: Text(item.$1),
                  subtitle: Text(item.$2),
                  onTap: () => Navigator.of(context).pop(item.$1),
                ),
              )
              .toList(growable: false),
        );
      },
    );

    if (selected == null) {
      return;
    }

    await ref.read(settingsProvider.notifier).setCurrency(selected);
  }

  Future<void> _handleAccountTap(FinanceSettings settings) async {
    if (!settings.hasAccount) {
      await _registerAccount();
      return;
    }
    if (!settings.accountSignedIn) {
      await _signInAccount();
      return;
    }
    await _showAccountMenu();
  }

  Future<void> _registerAccount() async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Тіркелу'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  autofocus: true,
                  decoration: const InputDecoration(hintText: 'Аты-жөніңіз'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'Email'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passController,
                  obscureText: true,
                  decoration: const InputDecoration(hintText: 'Құпиясөз'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Болдырмау'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Тіркелу'),
            ),
          ],
        );
      },
    );

    if (ok != true) {
      return;
    }

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passController.text;
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Барлық өрісті толтырыңыз.')),
      );
      return;
    }

    try {
      await ref
          .read(settingsProvider.notifier)
          .registerAccount(name: name, email: email, password: password);
    } on AuthFailure catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Тіркелгі сәтті ашылды.')));
  }

  Future<void> _signInAccount() async {
    final emailController = TextEditingController();
    final passController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Тіркелгіге кіру'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailController,
                  autofocus: true,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'Email'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passController,
                  obscureText: true,
                  decoration: const InputDecoration(hintText: 'Құпиясөз'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Болдырмау'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Кіру'),
            ),
          ],
        );
      },
    );
    if (ok != true) {
      return;
    }

    bool success = false;
    try {
      success = await ref
          .read(settingsProvider.notifier)
          .signInAccount(
            email: emailController.text.trim(),
            password: passController.text,
          );
    } on AuthFailure catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Сәтті кірдіңіз.' : 'Email не құпиясөз қате.'),
      ),
    );
  }

  Future<void> _showAccountMenu() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A1D24),
      showDragHandle: true,
      builder: (context) {
        final settings = ref.watch(settingsProvider);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Тіркелгі'),
                subtitle: Text(
                  '${settings.accountName ?? ''} (${settings.accountEmail ?? ''})',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Шығу'),
                onTap: () => Navigator.of(context).pop('logout'),
              ),
            ],
          ),
        );
      },
    );

    if (action == 'logout') {
      try {
        await ref.read(settingsProvider.notifier).signOutAccount();
      } on AuthFailure catch (e) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
        return;
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Тіркелгіден шықтыңыз.')));
    }
  }

  void _showCsvHint() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('CSV экспорты келесі жаңартуда қолжетімді болады.'),
      ),
    );
  }

  void _showPremiumInfo() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const PremiumScreen()));
  }

  void _showProfilesHint() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Профильдер функциясы келесі жаңартуда қосылады.'),
      ),
    );
  }

  void _showPanelSettingsHint() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Бас бет баптауы «Бас бет» ішіндегі сүзгіде тұр.'),
      ),
    );
  }

  Future<void> _recalculateBalances() async {
    final transactions = ref.read(transactionsProvider);
    final wallets = ref.read(walletsProvider);

    final totals = <String, double>{for (final wallet in wallets) wallet.id: 0};

    for (final tx in transactions) {
      final delta = tx.type == FinanceTransactionType.income
          ? tx.amount
          : -tx.amount;
      totals.update(
        tx.walletId,
        (value) => value + delta,
        ifAbsent: () => delta,
      );
    }

    final updated = wallets
        .map((wallet) => wallet.copyWith(balance: totals[wallet.id] ?? 0))
        .toList(growable: false);

    await ref.read(walletsProvider.notifier).setWallets(updated);

    if (!mounted) {
      return;
    }

    final total = updated.fold<double>(
      0,
      (sum, wallet) => sum + wallet.balance,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Баланс жаңартылды: ${KzFormatters.money(total)}'),
      ),
    );
  }

  Future<void> _clearData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Деректерді жою'),
        content: const Text(
          'Барлық операция мен баптау өшіріліп, демо дерек қайта жазылады.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Болдырмау'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Жою'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    final repository = ref.read(financeRepositoryProvider);
    await repository.clearAllData();

    await ref.read(appBootstrapProvider).loadForCurrentUser();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Деректер тазартылып, бастапқы күйге келтірілді.'),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24 * 0.9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: subtitleColor ?? const Color(0xFF9198A7),
                      fontSize: 20 * 0.8,
                      fontWeight: FontWeight.w600,
                      height: 1.24,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          trailing ??
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF777D89),
                size: 36,
              ),
        ],
      ),
    );

    if (onTap == null) {
      return content;
    }

    return InkWell(onTap: onTap, child: content);
  }
}
