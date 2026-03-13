import 'package:flutter/material.dart';

import 'tabs/dashboard_tab_screen.dart';
import 'tabs/history_tab_screen.dart';
import 'tabs/report_tab_screen.dart';
import 'tabs/settings_tab_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _index = 0;

  late final List<Widget> _tabs = const [
    DashboardTabScreen(),
    HistoryTabScreen(),
    ReportTabScreen(),
    SettingsTabScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Бас бет',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_rounded),
            selectedIcon: Icon(Icons.list_rounded),
            label: 'Тарих',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label: 'Есеп',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_rounded),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Баптаулар',
          ),
        ],
      ),
    );
  }
}
