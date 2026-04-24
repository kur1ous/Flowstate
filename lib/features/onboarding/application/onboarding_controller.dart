import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/application/settings_controller.dart';

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);

class OnboardingState {
  const OnboardingState({
    required this.currentPage,
    required this.strictMode,
    required this.sessionsPerVessel,
    required this.isSaving,
  });

  final int currentPage;
  final bool strictMode;
  final int sessionsPerVessel;
  final bool isSaving;

  OnboardingState copyWith({
    int? currentPage,
    bool? strictMode,
    int? sessionsPerVessel,
    bool? isSaving,
  }) {
    return OnboardingState(
      currentPage: currentPage ?? this.currentPage,
      strictMode: strictMode ?? this.strictMode,
      sessionsPerVessel: sessionsPerVessel ?? this.sessionsPerVessel,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    return const OnboardingState(
      currentPage: 0,
      strictMode: false,
      sessionsPerVessel: 6,
      isSaving: false,
    );
  }

  void setPage(int page) {
    state = state.copyWith(currentPage: page);
  }

  void setStrictMode(bool enabled) {
    state = state.copyWith(strictMode: enabled);
  }

  void setSessionsPerVessel(int value) {
    state = state.copyWith(sessionsPerVessel: value.clamp(3, 12));
  }

  Future<void> complete() async {
    state = state.copyWith(isSaving: true);
    await ref.read(settingsControllerProvider.notifier).markOnboardingComplete(
          strictMode: state.strictMode,
          sessionsPerVessel: state.sessionsPerVessel,
        );
    state = state.copyWith(isSaving: false);
  }

  Future<void> skip() async {
    await complete();
  }
}
