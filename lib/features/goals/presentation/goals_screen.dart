import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/goal_model.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../settings/providers/settings_provider.dart';
import '../providers/goal_providers.dart';

class GoalStyleOption {
  const GoalStyleOption({required this.icon, required this.color});

  final IconData icon;
  final Color color;
}

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  final _uuid = const Uuid();

  static const _styleOptions = [
    GoalStyleOption(icon: Icons.savings_rounded, color: Color(0xFF26A69A)),
    GoalStyleOption(
      icon: Icons.flight_takeoff_rounded,
      color: Color(0xFF42A5F5),
    ),
    GoalStyleOption(icon: Icons.home_rounded, color: Color(0xFF7E57C2)),
    GoalStyleOption(icon: Icons.shield_rounded, color: Color(0xFFFF7043)),
    GoalStyleOption(icon: Icons.beach_access_rounded, color: Color(0xFFFFB300)),
  ];

  Future<void> _openGoalForm({GoalModel? existing}) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: existing?.title ?? '');
    final targetController = TextEditingController(
      text: existing != null ? existing.targetAmount.toStringAsFixed(2) : '',
    );
    final currentController = TextEditingController(
      text: existing != null ? existing.currentAmount.toStringAsFixed(2) : '0',
    );

    DateTime? deadline = existing?.deadline;
    var selectedStyle = _styleOptions.firstWhere(
      (style) =>
          style.icon.codePoint == existing?.iconCodePoint &&
          style.color.toARGB32() == existing?.colorValue,
      orElse: () => _styleOptions.first,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing == null ? 'Мақсат қосу' : 'Мақсатты өңдеу',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Мақсат атауы',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Мақсат атауы бос болмауы керек.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: targetController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Мақсат сомасы',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Мақсат сомасын енгізіңіз.';
                        }
                        final target = double.tryParse(value.trim());
                        if (target == null || target <= 0) {
                          return 'Дұрыс оң сома енгізіңіз.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: currentController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Жиналған сома',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Жиналған соманы енгізіңіз.';
                        }
                        final amount = double.tryParse(value.trim());
                        if (amount == null || amount < 0) {
                          return 'Дұрыс сома енгізіңіз.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        title: const Text('Мерзім (міндетті емес)'),
                        subtitle: Text(
                          deadline == null
                              ? 'Мерзім таңдалмаған'
                              : Formatters.date(deadline!),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            deadline == null
                                ? Icons.calendar_month_rounded
                                : Icons.close_rounded,
                          ),
                          onPressed: () async {
                            if (deadline != null) {
                              setModalState(() => deadline = null);
                              return;
                            }

                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now().add(
                                const Duration(days: 30),
                              ),
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2100),
                            );

                            if (picked != null) {
                              setModalState(() => deadline = picked);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Карта стилі',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _styleOptions
                          .map((style) {
                            final selected = style == selectedStyle;
                            return ChoiceChip(
                              selected: selected,
                              avatar: CircleAvatar(
                                backgroundColor: style.color.withValues(
                                  alpha: 0.2,
                                ),
                                foregroundColor: style.color,
                                child: Icon(style.icon, size: 16),
                              ),
                              label: const Text('Стиль'),
                              onSelected: (_) {
                                setModalState(() => selectedStyle = style);
                              },
                            );
                          })
                          .toList(growable: false),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;

                          final target = double.parse(
                            targetController.text.trim(),
                          );
                          final current = double.parse(
                            currentController.text.trim(),
                          );
                          if (current > target) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Жиналған сома мақсат сомасынан аспауы керек.',
                                ),
                              ),
                            );
                            return;
                          }

                          final model = GoalModel(
                            id: existing?.id ?? _uuid.v4(),
                            title: titleController.text.trim(),
                            targetAmount: target,
                            currentAmount: current,
                            deadline: deadline,
                            colorValue: selectedStyle.color.toARGB32(),
                            iconCodePoint: selectedStyle.icon.codePoint,
                            createdAt: existing?.createdAt ?? DateTime.now(),
                          );

                          await ref.read(goalsProvider.notifier).save(model);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: Text(
                          existing == null ? 'Мақсат құру' : 'Өзгерісті сақтау',
                        ),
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

    titleController.dispose();
    targetController.dispose();
    currentController.dispose();
  }

  Future<void> _contributeToGoal(GoalModel goal) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Толықтыру: ${goal.title}'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Сома'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Сома бос болмауы керек.';
              }
              final amount = double.tryParse(value.trim());
              if (amount == null || amount <= 0) {
                return 'Дұрыс оң сома енгізіңіз.';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Болдырмау'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await ref
                  .read(goalsProvider.notifier)
                  .contribute(goal.id, double.parse(controller.text.trim()));
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Қосу'),
          ),
        ],
      ),
    );

    controller.dispose();
  }

  Future<void> _deleteGoal(GoalModel goal) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Мақсатты өшіру керек пе?'),
        content: const Text('Мақсат пен прогресс толық жойылады.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Болдырмау'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Өшіру'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await ref.read(goalsProvider.notifier).delete(goal.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(goalsProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Жинақ мақсаттары'),
        actions: [
          IconButton(
            onPressed: () => _openGoalForm(),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openGoalForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Мақсат қосу'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: goals.isEmpty
            ? const EmptyStateWidget(
                icon: Icons.flag_rounded,
                title: 'Мақсаттар әлі жоқ',
                message:
                    'Алғашқы жинақ мақсатыңызды қосып, тұрақты толықтырып отырыңыз.',
              )
            : ListView.builder(
                itemCount: goals.length,
                itemBuilder: (context, index) {
                  final goal = goals[index];
                  final color = Color(goal.colorValue);
                  final icon = IconData(
                    goal.iconCodePoint,
                    fontFamily: 'MaterialIcons',
                  );

                  final remaining = goal.targetAmount - goal.currentAmount;
                  final daysLeft = goal.deadline
                      ?.difference(DateTime.now())
                      .inDays;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: color.withValues(alpha: 0.18),
                                foregroundColor: color,
                                child: Icon(icon),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  goal.title,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'өңдеу') {
                                    _openGoalForm(existing: goal);
                                  }
                                  if (value == 'өшіру') {
                                    _deleteGoal(goal);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'өңдеу',
                                    child: Text('Өңдеу'),
                                  ),
                                  PopupMenuItem(
                                    value: 'өшіру',
                                    child: Text('Өшіру'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: goal.progress,
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(10),
                            color: color,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${Formatters.currency(goal.currentAmount, settings.currencyCode)} / ${Formatters.currency(goal.targetAmount, settings.currencyCode)}',
                          ),
                          Text(
                            'Қалғаны: ${Formatters.currency(remaining, settings.currencyCode)}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          if (daysLeft != null)
                            Text(
                              daysLeft >= 0
                                  ? '$daysLeft күн қалды'
                                  : 'Мерзім өтіп кетті',
                              style: TextStyle(
                                color: daysLeft >= 0
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant
                                    : Theme.of(context).colorScheme.error,
                              ),
                            ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.tonalIcon(
                              onPressed: goal.progress >= 1
                                  ? null
                                  : () => _contributeToGoal(goal),
                              icon: const Icon(Icons.add_rounded),
                              label: Text(
                                goal.progress >= 1
                                    ? 'Мақсат орындалды'
                                    : 'Толықтыру',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
