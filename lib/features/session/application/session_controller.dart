import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/lifecycle_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/session_model.dart';
import '../../settings/application/settings_controller.dart';
import '../data/session_repository.dart';
import 'session_state.dart';

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

class SessionController extends Notifier<SessionState> {
  Timer? _timer;
  LifecycleService? _lifecycleService;
  late SessionRepository _sessionRepository;
  late NotificationService _notificationService;

  DateTime? _startedAt;
  int _focusedSeconds = 0;

  @override
  SessionState build() {
    _sessionRepository = ref.read(sessionRepositoryProvider);
    _notificationService = ref.read(notificationServiceProvider);

    state = SessionState.initial();

    _lifecycleService ??= LifecycleService(
      onBackgrounded: onBackgrounded,
      onForegrounded: onForegrounded,
    )..start();

    ref.onDispose(() {
      _timer?.cancel();
      _lifecycleService?.stop();
      _lifecycleService = null;
    });

    unawaited(_initializeRuntime());
    return state;
  }

  void applyDurationMinutes(int minutes) {
    final duration = minutes.clamp(5, 90) * 60;
    if (state.status == SessionStatus.idle) {
      state = state.copyWith(totalSeconds: duration, remainingSeconds: duration);
    }
  }

  void applySessionsPerVessel(int value) {
    final safe = value.clamp(3, 12);
    state = state.copyWith(sessionsPerVessel: safe);
    unawaited(_refreshTodayProgress());
  }

  void applyStrictMode(bool strict) {
    state = state.copyWith(strictMode: strict);
  }

  void updateLabel(String value) {
    final normalized = value.trim();
    state = state.copyWith(
      label: normalized.isEmpty ? AppConstants.defaultSessionLabel : normalized,
    );
  }

  Future<void> startSession() async {
    if (state.status == SessionStatus.running) {
      return;
    }

    _timer?.cancel();
    _focusedSeconds = 0;
    _startedAt = DateTime.now();

    state = state.copyWith(
      status: SessionStatus.running,
      remainingSeconds: state.totalSeconds,
      showCompletionOverlay: false,
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      onTickForTest();
    });
  }

  Future<void> pauseSession() async {
    if (state.status != SessionStatus.running) {
      return;
    }

    _timer?.cancel();
    state = state.copyWith(status: SessionStatus.paused);
  }

  Future<void> resumeSession() async {
    if (state.status != SessionStatus.paused) {
      return;
    }

    state = state.copyWith(status: SessionStatus.running);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      onTickForTest();
    });
  }

  Future<void> abandonSession() async {
    if (state.status != SessionStatus.running && state.status != SessionStatus.paused) {
      return;
    }

    _timer?.cancel();

    final startedAt = _startedAt;
    if (startedAt != null && _focusedSeconds >= 60) {
      final abandoned = SessionModel(
        id: startedAt.microsecondsSinceEpoch.toString(),
        startedAt: startedAt,
        plannedDurationSeconds: state.totalSeconds,
        actualDurationSeconds: _focusedSeconds,
        completed: false,
        label: state.label,
      );
      await _sessionRepository.add(abandoned);
    }

    state = state.copyWith(
      status: SessionStatus.abandoned,
      showCompletionOverlay: false,
    );
    await _refreshTodayProgress();
  }

  Future<void> completeSession() async {
    _timer?.cancel();

    final startedAt = _startedAt ?? DateTime.now();
    final completed = SessionModel(
      id: startedAt.microsecondsSinceEpoch.toString(),
      startedAt: startedAt,
      plannedDurationSeconds: state.totalSeconds,
      actualDurationSeconds: state.totalSeconds,
      completed: true,
      label: state.label,
    );

    await _sessionRepository.add(completed);
    await _refreshTodayProgress();

    final completedCount = state.todayCompletedCount;
    state = state.copyWith(
      status: SessionStatus.completed,
      remainingSeconds: 0,
      showCompletionOverlay: true,
      lastCompletedLabel: state.label,
      lastCompletedCount: completedCount,
    );

    final settings = ref.read(settingsControllerProvider).value;
    if (settings?.notificationsEnabled ?? false) {
      await _notificationService.showSessionComplete(
        label: state.label,
        completedCount: completedCount,
      );
      await _notificationService.cancelStreakAtRisk();
      if (state.vesselFillPct >= 1) {
        await _notificationService.showVesselFull();
      }
    }
  }

  Future<void> resetTodayVessel() async {
    await _sessionRepository.deleteCompletedForDate(DateTime.now());
    await _refreshTodayProgress();
    await _updateStreakReminderForToday();
  }

  void dismissCompletionOverlay() {
    state = state.copyWith(
      status: SessionStatus.idle,
      remainingSeconds: state.totalSeconds,
      showCompletionOverlay: false,
    );
  }

  void onBackgrounded() {
    if (state.status != SessionStatus.running) {
      return;
    }

    final strictMode =
        ref.read(settingsControllerProvider).value?.strictMode ?? false;

    if (strictMode) {
      unawaited(abandonSession());
    } else {
      unawaited(pauseSession());
    }
  }

  void onForegrounded() {
    unawaited(_refreshOnForeground());
  }

  Future<void> onTickForTest() async {
    if (state.status != SessionStatus.running) {
      return;
    }

    final nextRemaining = state.remainingSeconds - 1;
    _focusedSeconds += 1;

    if (nextRemaining <= 0) {
      await completeSession();
      return;
    }

    state = state.copyWith(remainingSeconds: nextRemaining);
    if (DateTime.now().second == 0) {
      await _refreshTodayProgress();
    }
  }

  Future<void> _refreshTodayProgress() async {
    final allSessions = await _sessionRepository.getAll();
    final now = DateTime.now();

    final completedToday = allSessions
        .where((s) => s.completed && isSameLocalDate(s.startedAt, now))
        .length;

    final target = state.sessionsPerVessel <= 0 ? 1 : state.sessionsPerVessel;
    final fillPct = (completedToday / target).clamp(0, 1).toDouble();

    state = state.copyWith(
      todayCompletedCount: completedToday,
      vesselFillPct: fillPct,
    );
  }

  Future<void> _initializeRuntime() async {
    await _notificationService.initialize();
    await _refreshTodayProgress();
    await _updateStreakReminderForToday();
  }

  Future<void> _refreshOnForeground() async {
    await _refreshTodayProgress();
    await _updateStreakReminderForToday();
  }

  Future<void> _updateStreakReminderForToday() async {
    final settings = ref.read(settingsControllerProvider).value;
    if (settings == null || !settings.notificationsEnabled) {
      await _notificationService.cancelStreakAtRisk();
      return;
    }

    if (state.todayCompletedCount > 0) {
      await _notificationService.cancelStreakAtRisk();
      return;
    }

    await _notificationService.scheduleStreakAtRisk('20:00');
  }
}
