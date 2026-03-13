import 'package:flutter_riverpod/flutter_riverpod.dart';

enum OnboardingStage {
  welcome,
  onboarding,
  chaos,
  priorityGoal,
  improvement,
  financialGoals,
  notifications,
  wallets,
  categories,
}

class OnboardingState {
  const OnboardingState({
    required this.stage,
    required this.onboardingPage,
    this.priorityIndex,
    this.dailyNotification = true,
    this.tipsNotification = true,
    this.selectedGoal,
    this.selectedGoals = const <String>{},
    this.selectedCategories = const <String>{},
  });

  final OnboardingStage stage;
  final int onboardingPage;
  final int? priorityIndex;
  final bool dailyNotification;
  final bool tipsNotification;
  final String? selectedGoal;
  final Set<String> selectedGoals;
  final Set<String> selectedCategories;

  OnboardingState copyWith({
    OnboardingStage? stage,
    int? onboardingPage,
    int? priorityIndex,
    bool? dailyNotification,
    bool? tipsNotification,
    String? selectedGoal,
    Set<String>? selectedGoals,
    Set<String>? selectedCategories,
  }) {
    return OnboardingState(
      stage: stage ?? this.stage,
      onboardingPage: onboardingPage ?? this.onboardingPage,
      priorityIndex: priorityIndex ?? this.priorityIndex,
      dailyNotification: dailyNotification ?? this.dailyNotification,
      tipsNotification: tipsNotification ?? this.tipsNotification,
      selectedGoal: selectedGoal ?? this.selectedGoal,
      selectedGoals: selectedGoals ?? this.selectedGoals,
      selectedCategories: selectedCategories ?? this.selectedCategories,
    );
  }
}

final onboardingFlowProvider =
    NotifierProvider<OnboardingFlowNotifier, OnboardingState>(
      OnboardingFlowNotifier.new,
    );

class OnboardingFlowNotifier extends Notifier<OnboardingState> {
  static const List<OnboardingStage> _ordered = OnboardingStage.values;

  @override
  OnboardingState build() {
    return const OnboardingState(
      stage: OnboardingStage.welcome,
      onboardingPage: 0,
    );
  }

  bool previous() {
    final stageIndex = _ordered.indexOf(state.stage);
    if (stageIndex <= 0) {
      return false;
    }

    state = state.copyWith(stage: _ordered[stageIndex - 1]);
    return true;
  }

  void next() {
    final stageIndex = _ordered.indexOf(state.stage);
    if (stageIndex >= _ordered.length - 1) {
      return;
    }
    state = state.copyWith(stage: _ordered[stageIndex + 1]);
  }

  void setStage(OnboardingStage stage) {
    state = state.copyWith(stage: stage);
  }

  void setOnboardingPage(int page) {
    state = state.copyWith(onboardingPage: page);
  }

  void setPriorityIndex(int value) {
    state = state.copyWith(priorityIndex: value);
  }

  void setDailyNotification(bool value) {
    state = state.copyWith(dailyNotification: value);
  }

  void setTipsNotification(bool value) {
    state = state.copyWith(tipsNotification: value);
  }

  void setSelectedGoal(String id) {
    state = state.copyWith(selectedGoal: id);
  }

  void toggleLongGoal(String id) {
    final selected = {...state.selectedGoals};
    if (selected.contains(id)) {
      selected.remove(id);
    } else {
      selected.add(id);
    }
    state = state.copyWith(selectedGoals: selected);
  }

  void toggleCategory(String id) {
    final selected = {...state.selectedCategories};
    if (selected.contains(id)) {
      selected.remove(id);
    } else {
      selected.add(id);
    }
    state = state.copyWith(selectedCategories: selected);
  }
}
