import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/category_catalog.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/transaction_model.dart';
import '../../navigation/presentation/main_shell.dart';
import '../../settings/providers/settings_provider.dart';

enum _OnboardingStage {
  welcome,
  story,
  priorities,
  goals,
  reminders,
  wallets,
  categories,
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _storyController = PageController();

  _OnboardingStage _stage = _OnboardingStage.welcome;
  int _storyIndex = 0;
  bool _saving = false;

  int? _priorityIndex;
  int? _goalIndex;

  bool _dailyReminder = true;
  bool _tipsReminder = true;
  int _walletIndex = 0;

  final Set<String> _selectedCategoryIds = {'food', 'transport', 'bills'};

  static const List<String> _priorityOptions = [
    'Жинақтауды бастағым келеді',
    'Ақша қайда кететінін білгім келеді',
    'Жоспармен үнемді жұмсағым келеді',
    'Шығынға алаңдауды азайтқым келеді',
  ];

  static const List<String> _goalOptions = [
    'Ірі сатып алуға ақша жинау',
    'Қарызды тезірек жабу',
    'Инвестицияны бастау',
    'Күнделікті шығынды бақылау',
    'Қаржылық қауіпсіздік қорын құру',
  ];

  static const List<_WalletCardData> _wallets = [
    _WalletCardData(
      title: 'Қолма-қол',
      amount: '0 ₸',
      icon: Icons.account_balance_wallet_rounded,
      color: Color(0xFF6FAEDC),
    ),
    _WalletCardData(
      title: 'Карта',
      amount: '0 ₸',
      icon: Icons.credit_card_rounded,
      color: Color(0xFFF05A4B),
    ),
    _WalletCardData(
      title: 'Қосу',
      amount: '',
      icon: Icons.add_rounded,
      color: Color(0xFF090A0D),
    ),
  ];

  static const List<_StorySlide> _slides = [
    _StorySlide(
      title: 'Қаржылық\nбейберекет пе?',
      subtitle: 'Ақша бар жерде сенім бар.\nАл сізде бәрі бақылауда ма?',
      chips: [
        'Шығынды\nбақыламаймын',
        'Жинақ\nжоқ',
        'Жоспарлау\nқиын',
        'Көбірек\nжұмсаймын',
      ],
      illustrationColor: Color(0xFFF8D2DA),
      icon: Icons.sentiment_dissatisfied_rounded,
    ),
    _StorySlide(
      title: 'Бюджет OK —\nқаржыңыз тәртіпте',
      subtitle: 'Сабыр, түсінік және болашаққа сенім',
      chips: [
        'Қауіпсіздік\nқоры бар',
        'Қарыз\nжоқ',
        'Сатып алуды\nжоспарлаймын',
        'Ақшамды\nбасқарамын',
      ],
      illustrationColor: Color(0xFFD9EDCA),
      icon: Icons.emoji_events_rounded,
    ),
    _StorySlide(
      title: 'Қосымшаны\nбірге жақсартамыз',
      subtitle: 'Қысқа кіріспе арқылы\nқолданбаны өзіңізге бейімдейміз',
      chips: ['★★★★★', 'Ыңғайлы', 'Түсінікті', 'Тиімді'],
      illustrationColor: Color(0xFFE9DDE3),
      icon: Icons.reviews_rounded,
      isReview: true,
    ),
  ];

  @override
  void dispose() {
    _storyController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    if (_saving) {
      return;
    }

    setState(() => _saving = true);

    final settingsNotifier = ref.read(settingsProvider.notifier);
    await settingsNotifier.updateNotificationsEnabled(_dailyReminder);
    await settingsNotifier.completeOnboarding();
    await ref.read(sampleDataServiceProvider).seedIfNeeded();

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  void _showPickHint() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Бір нұсқаны таңдаңыз.')));
  }

  void _goBack() {
    switch (_stage) {
      case _OnboardingStage.welcome:
        return;
      case _OnboardingStage.story:
        if (_storyIndex > 0) {
          _storyController.previousPage(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
          );
        } else {
          setState(() => _stage = _OnboardingStage.welcome);
        }
      case _OnboardingStage.priorities:
        setState(() => _stage = _OnboardingStage.story);
      case _OnboardingStage.goals:
        setState(() => _stage = _OnboardingStage.priorities);
      case _OnboardingStage.reminders:
        setState(() => _stage = _OnboardingStage.goals);
      case _OnboardingStage.wallets:
        setState(() => _stage = _OnboardingStage.reminders);
      case _OnboardingStage.categories:
        setState(() => _stage = _OnboardingStage.wallets);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _stage == _OnboardingStage.welcome,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _goBack();
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: switch (_stage) {
          _OnboardingStage.welcome => _buildWelcome(),
          _OnboardingStage.story => _buildStoryCarousel(),
          _OnboardingStage.priorities => _buildQuestionPage(
            keyName: 'priorities',
            progress: 0.18,
            title: 'Қаржы есебінде\nсіз үшін ең маңыздысы не?',
            options: _priorityOptions,
            selectedIndex: _priorityIndex,
            onSelect: (value) => setState(() => _priorityIndex = value),
            onContinue: () {
              if (_priorityIndex == null) {
                _showPickHint();
                return;
              }
              setState(() => _stage = _OnboardingStage.goals);
            },
          ),
          _OnboardingStage.goals => _buildQuestionPage(
            keyName: 'goals',
            progress: 0.34,
            title: 'Негізгі қаржылық\nмақсаттарыңыз қандай?',
            options: _goalOptions,
            selectedIndex: _goalIndex,
            onSelect: (value) => setState(() => _goalIndex = value),
            onContinue: () {
              if (_goalIndex == null) {
                _showPickHint();
                return;
              }
              setState(() => _stage = _OnboardingStage.reminders);
            },
          ),
          _OnboardingStage.reminders => _buildReminderPage(),
          _OnboardingStage.wallets => _buildWalletPage(),
          _OnboardingStage.categories => _buildCategoriesPage(),
        },
      ),
    );
  }

  Widget _buildWelcome() {
    return Scaffold(
      key: const ValueKey('onboarding_welcome'),
      backgroundColor: const Color(0xFF050608),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: const Color(0xFFE94B62),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 18,
                      left: 18,
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.78),
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.attach_money_rounded,
                          color: Color(0xFFE94B62),
                          size: 38,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              const Text(
                'Бюджет OK-ке\nқош келдіңіз',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 44,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 28),
              const _WelcomeCheckRow(
                title: 'Шығын әрдайым бақылауда',
                subtitle:
                    'Қайда, қанша жұмсағаныңызды\nкүн сайын көріп отырасыз',
              ),
              const SizedBox(height: 20),
              const _WelcomeCheckRow(
                title: 'Болашақты жоспарлау оңай',
                subtitle: 'Жақсы құрылған бюджет\nмақсатқа тез жеткізеді',
              ),
              const Spacer(),
              Text(
                'Қаржы есебі — өмір сапасын\nжақсартатын күшті құрал',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.52),
                  fontSize: 19,
                  fontWeight: FontWeight.w500,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      setState(() => _stage = _OnboardingStage.story),
                  style: _mainButtonStyle(
                    bg: const Color(0xFF4D86E8),
                    fg: Colors.white,
                  ),
                  child: const Text('Жалғастыру'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _finishOnboarding,
                  style: _mainButtonStyle(
                    bg: const Color(0xFF25272D),
                    fg: Colors.white,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : const Text('Менде аккаунт бар'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoryCarousel() {
    return Scaffold(
      key: const ValueKey('onboarding_story'),
      backgroundColor: const Color(0xFFFF3B66),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _storyController,
                itemCount: _slides.length,
                onPageChanged: (value) => setState(() => _storyIndex = value),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 46,
                            height: 1.08,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide.subtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFFD2DC),
                            fontSize: 20,
                            height: 1.23,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(child: _StoryIllustration(slide: slide)),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            _CarouselDots(activeIndex: _storyIndex),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (_storyIndex < _slides.length - 1) {
                      _storyController.nextPage(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      );
                    } else {
                      setState(() => _stage = _OnboardingStage.priorities);
                    }
                  },
                  style: _mainButtonStyle(
                    bg: const Color(0xFFF2F3F5),
                    fg: const Color(0xFF121317),
                  ),
                  child: const Text('Жалғастыру'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionPage({
    required String keyName,
    required double progress,
    required String title,
    required List<String> options,
    required int? selectedIndex,
    required ValueChanged<int> onSelect,
    required VoidCallback onContinue,
  }) {
    return Scaffold(
      key: ValueKey('onboarding_question_$keyName'),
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
                        onPressed: _goBack,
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
                            color: const Color(0xFFFF3B66),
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
                        fontSize: 44,
                        height: 1.12,
                        color: Color(0xFF121318),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: ListView.separated(
                      itemCount: options.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final selected = selectedIndex == index;
                        return Material(
                          color: selected
                              ? const Color(0xFFFFE3EA)
                              : const Color(0xFFF8F8F9),
                          borderRadius: BorderRadius.circular(22),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => onSelect(index),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 20,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      options[index],
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                        height: 1.28,
                                      ),
                                    ),
                                  ),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: selected
                                          ? const Color(0xFFFF3B66)
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: selected
                                            ? const Color(0xFFFF3B66)
                                            : const Color(0xFFC5C7CE),
                                      ),
                                    ),
                                    child: selected
                                        ? const Icon(
                                            Icons.check,
                                            size: 16,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onContinue,
                      style: _mainButtonStyle(
                        bg: const Color(0xFF4D86E8),
                        fg: Colors.white,
                      ),
                      child: const Text('Жалғастыру'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderPage() {
    return Scaffold(
      key: const ValueKey('onboarding_reminders'),
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: _goBack,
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
                'Еске салулар',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Еске салу қосылғанда қолданушылар\nмақсатқа жиірек жетеді',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.62),
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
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
                    _ReminderSwitchTile(
                      title: 'Күнделікті шығын',
                      subtitle:
                          'Күн сайын шығын енгізуді еске салады,\nуақытын баптауда өзгерте аласыз',
                      value: _dailyReminder,
                      onChanged: (value) =>
                          setState(() => _dailyReminder = value),
                    ),
                    const SizedBox(height: 12),
                    _ReminderSwitchTile(
                      title: 'Кеңестер мен ұсыныстар',
                      subtitle:
                          'Аптасына 1 рет қысқа қаржылық\nкеңестер жібереміз',
                      value: _tipsReminder,
                      onChanged: (value) =>
                          setState(() => _tipsReminder = value),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      setState(() => _stage = _OnboardingStage.wallets),
                  style: _mainButtonStyle(
                    bg: const Color(0xFF4D86E8),
                    fg: Colors.white,
                  ),
                  child: const Text('Жалғастыру'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWalletPage() {
    return Scaffold(
      key: const ValueKey('onboarding_wallets'),
      backgroundColor: const Color(0xFF15171D),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: _goBack,
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Валюта мен\nәмияндарды таңдаңыз',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Кейін әмиянды қоса, өшіріп\nнемесе өзгерте аласыз',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.52),
                  fontSize: 19,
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
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '₸',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.chevron_right_rounded, color: Colors.white70),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: List.generate(_wallets.length, (index) {
                  final data = _wallets[index];
                  final selected = _walletIndex == index;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _walletIndex = index),
                      child: Column(
                        children: [
                          Text(
                            data.title,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              color: data.color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Icon(
                              data.icon,
                              color: Colors.white,
                              size: 38,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            data.amount,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      setState(() => _stage = _OnboardingStage.categories),
                  style: _mainButtonStyle(
                    bg: const Color(0xFF3E7BE4),
                    fg: Colors.white,
                  ),
                  child: const Text('Жалғастыру'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesPage() {
    final categories = CategoryCatalog.forType(TransactionType.expense);

    return Scaffold(
      key: const ValueKey('onboarding_categories'),
      backgroundColor: const Color(0xFF15171D),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: _goBack,
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Шығын\nсанаттарын таңдаңыз',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Кейін санаттарды еркін\nөзгертіп, бюджет байлай аласыз',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 19,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  itemCount: math.min(categories.length, 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 0.76,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final selected = _selectedCategoryIds.contains(category.id);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selected) {
                            _selectedCategoryIds.remove(category.id);
                          } else {
                            _selectedCategoryIds.add(category.id);
                          }
                        });
                      },
                      child: Column(
                        children: [
                          Text(
                            category.label,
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
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? category.color
                                  : const Color(0xFF383B43),
                              border: Border.all(
                                color: selected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                            child: Icon(
                              category.icon,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving
                      ? null
                      : () {
                          if (_selectedCategoryIds.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Кемі бір санатты таңдаңыз.'),
                              ),
                            );
                            return;
                          }
                          _finishOnboarding();
                        },
                  style: _mainButtonStyle(
                    bg: const Color(0xFF3E7BE4),
                    fg: Colors.white,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : const Text('Жалғастыру'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ButtonStyle _mainButtonStyle({required Color bg, required Color fg}) {
    return FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(62),
      backgroundColor: bg,
      foregroundColor: fg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
    );
  }
}

class _WelcomeCheckRow extends StatelessWidget {
  const _WelcomeCheckRow({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.check_rounded, size: 40, color: Color(0xFF61E27C)),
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
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.84),
                  fontSize: 17,
                  height: 1.24,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CarouselDots extends StatelessWidget {
  const _CarouselDots({required this.activeIndex});

  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (index) {
        final isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          width: isActive ? 16 : 10,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isActive
                ? Colors.white
                : Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }),
    );
  }
}

class _ReminderSwitchTile extends StatelessWidget {
  const _ReminderSwitchTile({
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
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 18,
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

class _StorySlide {
  const _StorySlide({
    required this.title,
    required this.subtitle,
    required this.chips,
    required this.illustrationColor,
    required this.icon,
    this.isReview = false,
  });

  final String title;
  final String subtitle;
  final List<String> chips;
  final Color illustrationColor;
  final IconData icon;
  final bool isReview;
}

class _StoryIllustration extends StatelessWidget {
  const _StoryIllustration({required this.slide});

  final _StorySlide slide;

  @override
  Widget build(BuildContext context) {
    if (slide.isReview) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            width: 126,
            height: 126,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE8EAEE),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 4,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 74,
              color: Color(0xFF8A8D93),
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
                  style: TextStyle(fontSize: 30, color: Color(0xFFF6B10A)),
                ),
                SizedBox(height: 8),
                Text(
                  'Бұл қосымша өте ыңғайлы:\nбюджет бір жерде, бәрі анық.\nКүн сайын қолданамын.',
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.35,
                    color: Color(0xFF1D1E22),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Positioned(
              left: 16,
              right: 16,
              top: constraints.maxHeight * 0.26,
              bottom: 28,
              child: Container(
                decoration: BoxDecoration(
                  color: slide.illustrationColor,
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 178,
                height: 178,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 14,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Icon(
                  slide.icon,
                  size: 90,
                  color: const Color(0xFFFF3B66),
                ),
              ),
            ),
            Positioned(
              top: constraints.maxHeight * 0.27,
              left: 0,
              child: _StoryChip(text: slide.chips[0]),
            ),
            Positioned(
              top: constraints.maxHeight * 0.22,
              right: 0,
              child: _StoryChip(text: slide.chips[1]),
            ),
            Positioned(
              bottom: constraints.maxHeight * 0.21,
              left: 10,
              child: _StoryChip(text: slide.chips[2]),
            ),
            Positioned(
              bottom: constraints.maxHeight * 0.17,
              right: 6,
              child: _StoryChip(text: slide.chips[3]),
            ),
          ],
        );
      },
    );
  }
}

class _StoryChip extends StatelessWidget {
  const _StoryChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 146),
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
          fontWeight: FontWeight.w600,
          color: Color(0xFF23242A),
        ),
      ),
    );
  }
}

class _WalletCardData {
  const _WalletCardData({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  final String title;
  final String amount;
  final IconData icon;
  final Color color;
}
