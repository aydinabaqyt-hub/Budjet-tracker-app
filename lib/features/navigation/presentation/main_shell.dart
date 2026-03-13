import 'package:flutter/material.dart';

import '../../budgets/presentation/budgets_screen.dart';
import '../../goals/presentation/goals_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../transactions/presentation/transactions_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(onNavigateTab: _navigateTo),
      const TransactionsScreen(),
      const BudgetsScreen(),
      const GoalsScreen(),
      const SettingsScreen(),
    ];
  }

  void _navigateTo(int index) {
    if (!mounted) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Басты'),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'Тарих',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Бюджет',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_rounded),
            label: 'Мақсат',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_rounded),
            label: 'Баптау',
          ),
        ],
      ),
    );
  }
}
