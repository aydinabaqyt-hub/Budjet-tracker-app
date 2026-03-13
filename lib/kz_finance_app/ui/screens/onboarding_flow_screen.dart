import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/wallet_model.dart';
import '../../providers/finance_providers.dart';
import '../../providers/onboarding_flow_provider.dart';
import '../widgets/finance_icon.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/red_dots_indicator.dart';
import '../widgets/rounded_option_tile.dart';
import 'main_shell_screen.dart';

const Color kBrandColor = Color(0xFF5A63E8);
const Color kBrandSoftText = Color(0xFFC9D0FF);

class OnboardingFlowScreen extends ConsumerStatefulWidget {
  const OnboardingFlowScreen({super.key});

  @override
  ConsumerState<OnboardingFlowScreen> createState() =>
      _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends ConsumerState<OnboardingFlowScreen> {
  final PageController _onboardingController = PageController();
  late final List<Widget> _onboardingPages;

  bool _finishing = false;
  int _walletIndex = 0;
  int _onboardingPage = 0;

  static const List<_OnboardingSlideData> _onboardingSlides = [
    _OnboardingSlideData(
      title: 'Қаржыңызды\nбақылаңыз',
      description:
          'Шығындарыңызды тіркеп, ақшаңыздың\nқайда кетіп жатқанын біліңіз.',
      icon: Icons.receipt_long_rounded,
      bubbleColor: Color(0xFFD8DEFF),
      bubbleTexts: [
        'Бақылау жоқ',
        'Жинақ жоқ',
        'Түсініксіз шығындар',
        'Артық жұмсау',
      ],
    ),
    _OnboardingSlideData(
      title: 'Қаржылық\nжоспар құрыңыз',
      description: 'Жақсы жоспарланған бюджет\nмақсаттарға жетуге көмектеседі.',
      icon: Icons.track_changes_rounded,
      bubbleColor: Color(0xFFDBECD7),
      bubbleTexts: [
        'Мақсат бар',
        'Жоспар бар',
        'Қарыз азаяды',
        'Тұрақты тәртіп',
      ],
    ),
    _OnboardingSlideData(
      title: 'Қаржылық\nтәртіп',
      description: 'Ақшаны басқару өмір сапасын\nжақсартады.',
      icon: Icons.auto_graph_rounded,
      bubbleColor: Color(0xFFDFE1F4),
      bubbleTexts: ['Күнделікті есеп', 'Айлық талдау', 'Бақылау', 'Нәтиже'],
    ),
  ];

  static const List<String> _priorityOptions = [
    'Жинақтауды бастау',
    'Ақшаның қайда кететінін түсіну',
    'Жоспар бойынша жұмсау',
    'Шығындар туралы уайымдамау',
  ];

  @override
  void initState() {
    super.initState();
    _onboardingPages = _onboardingSlides
        .map((slide) => _OnboardingSlidePage(data: slide))
        .toList(growable: false);
  }

  @override
  void dispose() {
    _onboardingController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_finishing) {
      return;
    }

    final flowState = ref.read(onboardingFlowProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    setState(() => _finishing = true);

    await settingsNotifier.setDailyNotifications(flowState.dailyNotification);
    await settingsNotifier.setTipsNotifications(flowState.tipsNotification);
    await settingsNotifier.setCurrency('Қазақстан теңгесі (₸)');
    await settingsNotifier.completeOnboarding();

    final selectedGoal = flowState.selectedGoal;
    if (selectedGoal != null) {
      await ref.read(goalsProvider.notifier).selectGoal(selectedGoal);
    }

    final availableCategories = ref.read(categoriesProvider);
    final selectedCategories = flowState.selectedCategories.isEmpty
        ? availableCategories.take(4).map((item) => item.id).toSet()
        : flowState.selectedCategories;

    await ref.read(categoriesProvider.notifier).setSelected(selectedCategories);

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShellScreen()),
    );
  }

  void _nextFromOnboarding() {
    if (_onboardingPage < _onboardingSlides.length - 1) {
      _onboardingController.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
      return;
    }

    ref.read(onboardingFlowProvider.notifier).setStage(OnboardingStage.chaos);
  }

  void _goBack(OnboardingState state) {
    final flow = ref.read(onboardingFlowProvider.notifier);

    if (state.stage == OnboardingStage.onboarding && _onboardingPage > 0) {
      _onboardingController.previousPage(
        duration: const Duration(milliseconds: 230),
        curve: Curves.easeOut,
      );
      return;
    }

    flow.previous();
  }

  @override
  Widget build(BuildContext context) {
    final flowState = ref.watch(onboardingFlowProvider);

    return PopScope(
      canPop: flowState.stage == OnboardingStage.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _goBack(flowState);
        }
      },
      child: switch (flowState.stage) {
        OnboardingStage.welcome => _buildWelcome(),
        OnboardingStage.onboarding => _buildOnboarding(),
        OnboardingStage.chaos => _buildChaos(),
        OnboardingStage.priorityGoal => _buildPriorityQuestion(flowState),
        OnboardingStage.improvement => _buildImprovement(),
        OnboardingStage.financialGoals => _buildFinancialGoals(flowState),
        OnboardingStage.notifications => _buildNotifications(flowState),
        OnboardingStage.wallets => _buildWalletSetup(),
        OnboardingStage.categories => _buildCategorySelection(flowState),
      },
    );
  }

  Widget _buildWelcome() {
    final flow = ref.read(onboardingFlowProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 116,
                height: 116,
                decoration: BoxDecoration(
                  color: kBrandColor,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 17,
                      left: 18,
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white70, width: 3),
                        ),
                      ),
                    ),
                    const Center(
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.savings_rounded,
                          color: kBrandColor,
                          size: 38,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              const Text(
                'Qamqor-ға\nқош келдіңіз',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 24),
              const _CheckLine(
                title: 'Шығындарыңыз бақылауда',
                description: 'Шығындарды тіркеп,\nақша ағынын анық көресіз',
              ),
              const SizedBox(height: 20),
              const _CheckLine(
                title: 'Болашақты жоспарлаңыз',
                description: 'Дұрыс бюджет мақсатқа\nжүйелі түрде жеткізеді',
              ),
              const Spacer(),
              Text(
                'Қаржы есебі — өмір сапасын\nарттыратын тиімді құрал',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.45),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 18),
              PrimaryActionButton(
                label: 'Жалғастыру',
                onPressed: () => flow.setStage(OnboardingStage.onboarding),
                backgroundColor: kBrandColor,
              ),
              const SizedBox(height: 12),
              PrimaryActionButton(
                label: 'Менде тіркелгі бар',
                onPressed: _finishing ? null : _finish,
                backgroundColor: const Color(0xFF25272D),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOnboarding() {
    return Scaffold(
      backgroundColor: kBrandColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _onboardingController,
                allowImplicitScrolling: true,
                onPageChanged: (index) {
                  if (mounted) {
                    setState(() => _onboardingPage = index);
                  }
                },
                children: _onboardingPages,
              ),
            ),
            RedDotsIndicator(total: 6, active: _onboardingPage),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
              child: PrimaryActionButton(
                label: 'Жалғастыру',
                onPressed: _nextFromOnboarding,
                backgroundColor: const Color(0xFFF1F1F2),
                foregroundColor: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChaos() {
    final flow = ref.read(onboardingFlowProvider.notifier);

    return Scaffold(
      backgroundColor: kBrandColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const Text(
                'Қаржылық хаос?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Ақша бар жерде сенімділік бар.\nАл ол қайда?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: kBrandSoftText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              const Expanded(child: _ChaosIllustration()),
              const SizedBox(height: 8),
              const RedDotsIndicator(total: 6, active: 0),
              const SizedBox(height: 16),
              PrimaryActionButton(
                label: 'Жалғастыру',
                onPressed: () => flow.setStage(OnboardingStage.priorityGoal),
                backgroundColor: const Color(0xFFF1F1F2),
                foregroundColor: Colors.black,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityQuestion(OnboardingState state) {
    return _QuestionScaffold(
      progress: 0.18,
      title: 'Сіз үшін қаржы\nесебінде ең маңыздысы не?',
      options: _priorityOptions,
      selectedIndex: state.priorityIndex,
      onBack: () => _goBack(state),
      onSelect: (index) {
        ref.read(onboardingFlowProvider.notifier).setPriorityIndex(index);
      },
      onContinue: () {
        if (state.priorityIndex == null) {
          _showChooseHint();
          return;
        }

        ref
            .read(onboardingFlowProvider.notifier)
            .setStage(OnboardingStage.improvement);
      },
    );
  }

  Widget _buildImprovement() {
    final flow = ref.read(onboardingFlowProvider.notifier);

    return Scaffold(
      backgroundColor: kBrandColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const Text(
                'Бізге жақсартуға\nкөмектесіңіз',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Қосымшаны жақсарту үшін\nпікір қалдырыңыз.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: kBrandSoftText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 122,
                      height: 122,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFE7E8ED),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.52),
                          width: 4,
                        ),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 74,
                        color: Color(0xFF848892),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F1F3),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '★★★★★',
                            style: TextStyle(
                              fontSize: 30,
                              color: Color(0xFFF7B109),
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Бұл қосымша бюджет жүргізуге\nөте ыңғайлы және түсінікті.\nКүн сайын қолданамын.',
                            style: TextStyle(
                              color: Color(0xFF1C1D20),
                              fontSize: 17,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const RedDotsIndicator(total: 6, active: 2),
              const SizedBox(height: 16),
              PrimaryActionButton(
                label: 'Жалғастыру',
                onPressed: () => flow.setStage(OnboardingStage.financialGoals),
                backgroundColor: const Color(0xFFF1F1F2),
                foregroundColor: Colors.black,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFinancialGoals(OnboardingState state) {
    final goals = ref.watch(goalsProvider);

    return _QuestionScaffold(
      progress: 0.34,
      title: 'Сіздің негізгі\nқаржылық мақсаттарыңыз\nқандай?',
      options: goals.map((goal) => goal.title).toList(growable: false),
      selectedIndex: state.selectedGoal == null
          ? null
          : goals.indexWhere((goal) => goal.id == state.selectedGoal),
      onBack: () => _goBack(state),
      onSelect: (index) {
        if (index < 0 || index >= goals.length) {
          return;
        }
        ref
            .read(onboardingFlowProvider.notifier)
            .setSelectedGoal(goals[index].id);
      },
      onContinue: () {
        if (state.selectedGoal == null) {
          _showChooseHint();
          return;
        }

        ref
            .read(onboardingFlowProvider.notifier)
            .setStage(OnboardingStage.notifications);
      },
    );
  }

  Widget _buildNotifications(OnboardingState state) {
    final flow = ref.read(onboardingFlowProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => _goBack(state),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text('🔔', style: TextStyle(fontSize: 84)),
              const SizedBox(height: 8),
              const Text(
                'Еске салғыштар',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Хабарламаларды қосқан қолданушылар\nөз мақсаттарына жиі жетеді.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.62),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.24,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2D34),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _NotificationSwitchTile(
                      title: 'Күнделікті шығындар',
                      subtitle: 'Күн сайын шығын енгізуді еске салады',
                      value: state.dailyNotification,
                      onChanged: flow.setDailyNotification,
                    ),
                    const SizedBox(height: 12),
                    _NotificationSwitchTile(
                      title: 'Қаржылық кеңестер',
                      subtitle: 'Аптасына бір рет пайдалы қысқа кеңес',
                      value: state.tipsNotification,
                      onChanged: flow.setTipsNotification,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryActionButton(
                label: 'Жалғастыру',
                onPressed: () => flow.setStage(OnboardingStage.wallets),
                backgroundColor: kBrandColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWalletSetup() {
    final wallets = ref.watch(walletsProvider);
    final flow = ref.read(onboardingFlowProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFF15171D),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => _goBack(ref.read(onboardingFlowProvider)),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Валютаны және\nәмияндарды таңдаңыз',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Кейін әмияндарды қосып, өшіріп\nжәне өзгерте аласыз',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.52),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F242D),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Қазақстан теңгесі',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30 * 0.9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '₸',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 42 * 0.8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.chevron_right_rounded, color: Colors.white70),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  ...List.generate(math.min(wallets.length, 2), (index) {
                    final wallet = wallets[index];
                    return Expanded(
                      child: _WalletCircleItem(
                        wallet: wallet,
                        selected: _walletIndex == index,
                        onTap: () => setState(() => _walletIndex = index),
                      ),
                    );
                  }),
                  Expanded(
                    child: _AddWalletCircle(
                      selected: _walletIndex == 2,
                      onTap: () {
                        setState(() => _walletIndex = 2);
                        _showAddWalletDialog();
                      },
                    ),
                  ),
                ],
              ),
              const Spacer(),
              PrimaryActionButton(
                label: 'Жалғастыру',
                onPressed: () => flow.setStage(OnboardingStage.categories),
                backgroundColor: kBrandColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelection(OnboardingState state) {
    final categories = ref.watch(categoriesProvider);
    final flow = ref.read(onboardingFlowProvider.notifier);

    final selected = state.selectedCategories;

    return Scaffold(
      backgroundColor: const Color(0xFF15171D),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => _goBack(state),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Шығын санаттарын\nқосыңыз',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  height: 1.06,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Кейін санаттарды өзгертіп,\nоларға бюджет орната аласыз.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  itemCount: math.min(categories.length, 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 0.76,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = selected.contains(category.id);

                    return GestureDetector(
                      onTap: () => flow.toggleCategory(category.id),
                      child: Column(
                        children: [
                          Text(
                            category.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 7),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 170),
                            width: 74,
                            height: 74,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? Color(category.colorValue)
                                  : const Color(0xFF383B43),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Icon(
                              categoryIcon(category.iconKey),
                              color: Colors.white,
                              size: 35,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              PrimaryActionButton(
                label: 'Жалғастыру',
                onPressed: _finishing
                    ? null
                    : () {
                        if (selected.isEmpty) {
                          _showMessage('Кемі бір санатты таңдаңыз.');
                          return;
                        }
                        _finish();
                      },
                backgroundColor: kBrandColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddWalletDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Жаңа әмиян'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Әмиян атауы'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Болдырмау'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Қосу'),
            ),
          ],
        );
      },
    );

    if (name == null || name.isEmpty) {
      return;
    }

    await ref.read(walletsProvider.notifier).addWallet(name);
  }

  void _showChooseHint() {
    _showMessage('Бір нұсқаны таңдаңыз.');
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _QuestionScaffold extends StatelessWidget {
  const _QuestionScaffold({
    required this.progress,
    required this.title,
    required this.options,
    required this.selectedIndex,
    required this.onSelect,
    required this.onBack,
    required this.onContinue,
  });

  final double progress;
  final String title;
  final List<String> options;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1EBEE),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              left: -90,
              right: -90,
              bottom: -165,
              child: Container(
                height: 265,
                decoration: const BoxDecoration(
                  color: Color(0xFFF2DADF),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.elliptical(420, 170),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: onBack,
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 30,
                          color: Color(0xFF64666C),
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 11,
                            backgroundColor: const Color(0xFFCBCCD1),
                            color: kBrandColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 30,
                        height: 1.1,
                        color: Color(0xFF121318),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: ListView.separated(
                      itemCount: options.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return RoundedOptionTile(
                          label: options[index],
                          selected: selectedIndex == index,
                          onTap: () => onSelect(index),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  PrimaryActionButton(
                    label: 'Жалғастыру',
                    onPressed: onContinue,
                    backgroundColor: kBrandColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckLine extends StatelessWidget {
  const _CheckLine({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.check_rounded, color: Color(0xFF61E27C), size: 42),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.84),
                  fontSize: 15,
                  height: 1.22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.title,
    required this.description,
    required this.icon,
    required this.bubbleColor,
    required this.bubbleTexts,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color bubbleColor;
  final List<String> bubbleTexts;
}

class _OnboardingSlidePage extends StatelessWidget {
  const _OnboardingSlidePage({required this.data});

  final _OnboardingSlideData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
      child: Column(
        children: [
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.w800,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            data.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: kBrandSoftText,
              fontSize: 16,
              height: 1.24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: RepaintBoundary(child: _OnboardingIllustration(data: data)),
          ),
        ],
      ),
    );
  }
}

class _OnboardingIllustration extends StatelessWidget {
  const _OnboardingIllustration({required this.data});

  final _OnboardingSlideData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Positioned(
              left: 10,
              right: 10,
              top: constraints.maxHeight * 0.28,
              bottom: 24,
              child: Container(
                decoration: BoxDecoration(
                  color: data.bubbleColor,
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 176,
                height: 176,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: const [],
                ),
                child: Icon(data.icon, size: 92, color: kBrandColor),
              ),
            ),
            Positioned(
              top: constraints.maxHeight * 0.28,
              left: 0,
              child: _Bubble(text: data.bubbleTexts[0]),
            ),
            Positioned(
              top: constraints.maxHeight * 0.22,
              right: 0,
              child: _Bubble(text: data.bubbleTexts[1]),
            ),
            Positioned(
              bottom: constraints.maxHeight * 0.20,
              left: 8,
              child: _Bubble(text: data.bubbleTexts[2]),
            ),
            Positioned(
              bottom: constraints.maxHeight * 0.16,
              right: 6,
              child: _Bubble(text: data.bubbleTexts[3]),
            ),
          ],
        );
      },
    );
  }
}

class _ChaosIllustration extends StatelessWidget {
  const _ChaosIllustration();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Positioned(
              left: 16,
              right: 16,
              top: constraints.maxHeight * 0.24,
              bottom: 18,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8D0D9),
                  borderRadius: BorderRadius.circular(34),
                ),
              ),
            ),
            const Align(
              alignment: Alignment.center,
              child: Icon(
                Icons.sentiment_very_dissatisfied_rounded,
                size: 180,
                color: Color(0xFF517EC5),
              ),
            ),
            Positioned(
              top: constraints.maxHeight * 0.26,
              left: 0,
              child: const _Bubble(text: 'Шығын\nбақылаусыз'),
            ),
            Positioned(
              top: constraints.maxHeight * 0.19,
              right: 0,
              child: const _Bubble(text: 'Жинақ\nжоқ'),
            ),
            Positioned(
              bottom: constraints.maxHeight * 0.22,
              left: 12,
              child: const _Bubble(text: 'Жоспарлау\nқиын'),
            ),
            Positioned(
              bottom: constraints.maxHeight * 0.18,
              right: 10,
              child: const _Bubble(text: 'Түсініксіз\nшығындар'),
            ),
          ],
        );
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 144),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          height: 1.15,
          fontWeight: FontWeight.w700,
          color: Color(0xFF23242A),
        ),
      ),
    );
  }
}

class _NotificationSwitchTile extends StatelessWidget {
  const _NotificationSwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 15,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: const Color(0xFF65D568),
          activeThumbColor: Colors.white,
        ),
      ],
    );
  }
}

class _WalletCircleItem extends StatelessWidget {
  const _WalletCircleItem({
    required this.wallet,
    required this.selected,
    required this.onTap,
  });

  final FinanceWallet wallet;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 102,
        child: Column(
          children: [
            Text(
              wallet.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Color(wallet.colorValue),
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.2),
                ),
              ),
              child: Icon(
                walletIcon(wallet.iconKey),
                color: Colors.white,
                size: 38,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${wallet.balance.toStringAsFixed(0)} ₸',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddWalletCircle extends StatelessWidget {
  const _AddWalletCircle({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 102,
        child: Column(
          children: [
            Text(
              'Қосу',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.2),
                ),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 6),
            const Text('', style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
