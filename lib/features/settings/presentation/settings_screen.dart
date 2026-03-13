import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_providers.dart';
import '../../budgets/providers/budget_providers.dart';
import '../../goals/providers/goal_providers.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _exporting = false;
  bool _resetting = false;

  Future<void> _pickReminderTime() async {
    final settings = ref.read(settingsProvider);
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
    );

    if (time == null) return;

    await ref.read(settingsProvider.notifier).updateReminderTime(time);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Еске салу уақыты: ${time.format(context)}.')),
    );
  }

  Future<void> _exportTransactions() async {
    setState(() => _exporting = true);

    final transactions = ref.read(transactionsProvider);
    if (transactions.isEmpty) {
      setState(() => _exporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Экспорттайтын транзакциялар жоқ.')),
      );
      return;
    }

    final path = await ref
        .read(exportServiceProvider)
        .exportTransactionsToCsv(transactions);

    if (!mounted) return;
    setState(() => _exporting = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Файл сақталды: $path')));
  }

  Future<void> _resetDemoData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Демо деректерін қайта жүктейсіз бе?'),
        content: const Text(
          'Жергілікті дерек өшіріліп, демо үлгілер қайта қосылады.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Болдырмау'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Қайта жүктеу'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _resetting = true);
    await ref.read(sampleDataServiceProvider).resetAndSeed();

    ref.invalidate(transactionsProvider);
    ref.invalidate(budgetsProvider);
    ref.invalidate(goalsProvider);

    if (!mounted) return;
    setState(() => _resetting = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Демо деректері жаңартылды.')));
  }

  Future<void> _replayOnboarding() async {
    await ref.read(settingsProvider.notifier).resetOnboarding();
    if (!mounted) return;

    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Баптаулар')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.person_rounded,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              title: const Text(
                'Профиль',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Жеке қаржы пайдаланушысы'),
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Өңдеу'),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Жалпы баптаулар',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: settings.currencyCode,
                    decoration: const InputDecoration(labelText: 'Валюта'),
                    items: AppConstants.supportedCurrencies
                        .map(
                          (currency) => DropdownMenuItem<String>(
                            value: currency,
                            child: Text(currency),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) {
                        ref
                            .read(settingsProvider.notifier)
                            .updateCurrency(value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_rounded),
                        label: Text('Ашық'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_rounded),
                        label: Text('Қараңғы'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.settings_suggest_rounded),
                        label: Text('Жүйе'),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (selection) {
                      ref
                          .read(settingsProvider.notifier)
                          .updateTheme(selection.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Күнделікті еске салу'),
                    subtitle: const Text('Шығындарды енгізуді еске салады.'),
                    value: settings.notificationsEnabled,
                    onChanged: (value) {
                      ref
                          .read(settingsProvider.notifier)
                          .updateNotificationsEnabled(value);
                    },
                  ),
                  if (settings.notificationsEnabled)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Еске салу уақыты'),
                      subtitle: Text(
                        TimeOfDay(
                          hour: settings.reminderHour,
                          minute: settings.reminderMinute,
                        ).format(context),
                      ),
                      trailing: const Icon(Icons.schedule_rounded),
                      onTap: _pickReminderTime,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.file_download_rounded),
                    title: const Text('Транзакцияларды файлға экспорттау'),
                    subtitle: const Text('Файл құрылғы жадына сақталады.'),
                    trailing: _exporting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.chevron_right_rounded),
                    onTap: _exporting ? null : _exportTransactions,
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.refresh_rounded),
                    title: const Text('Демо деректерін қайта жүктеу'),
                    subtitle: const Text(
                      'Барлығын тазалап, үлгі деректерді қосу.',
                    ),
                    trailing: _resetting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.chevron_right_rounded),
                    onTap: _resetting ? null : _resetDemoData,
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.slideshow_rounded),
                    title: const Text('Кіріспе беттерді қайта көрсету'),
                    subtitle: const Text('Кіріспе беттерді қайта ашу.'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _replayOnboarding,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Қосымша туралы',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 8),
                  Text('Қаржы Бақылауы 1.0.0 нұсқасы'),
                  Text(
                    'Жергілікті сақтауымен жұмыс істейтін қаржы қолданбасы.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
