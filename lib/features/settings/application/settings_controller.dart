import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/settings_model.dart';
import '../data/settings_repository.dart';

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, SettingsModel>(
  SettingsController.new,
);

class SettingsController extends AsyncNotifier<SettingsModel> {
  @override
  Future<SettingsModel> build() {
    return ref.read(settingsRepositoryProvider).load();
  }

  Future<void> save(SettingsModel settings) async {
    state = AsyncData(settings);
    await ref.read(settingsRepositoryProvider).save(settings);
  }

  Future<void> markOnboardingComplete({
    required bool strictMode,
    required int sessionsPerVessel,
  }) async {
    final current = state.value ?? SettingsModel.defaults();
    final updated = current.copyWith(
      strictMode: strictMode,
      sessionsPerVessel: sessionsPerVessel,
      onboardingComplete: true,
    );
    await save(updated);
  }

  Future<void> setStrictMode(bool value) async {
    final current = state.value ?? await build();
    await save(current.copyWith(strictMode: value));
  }

  Future<void> setSessionsPerVessel(int value) async {
    final clamped = value.clamp(3, 12);
    final current = state.value ?? await build();
    await save(current.copyWith(sessionsPerVessel: clamped));
  }
}
