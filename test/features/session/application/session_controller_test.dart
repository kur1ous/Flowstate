import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flowstate/core/services/notification_service.dart';
import 'package:flowstate/features/session/application/session_controller.dart';
import 'package:flowstate/features/session/data/session_repository.dart';
import 'package:flowstate/features/settings/application/settings_controller.dart';
import 'package:flowstate/features/settings/data/settings_repository.dart';
import 'package:flowstate/models/session_model.dart';
import 'package:flowstate/models/settings_model.dart';

class MemorySessionRepository implements SessionRepository {
  final List<SessionModel> items = [];

  @override
  Future<void> add(SessionModel session) async {
    items.removeWhere((element) => element.id == session.id);
    items.add(session);
  }

  @override
  Future<void> deleteById(String id) async {
    items.removeWhere((element) => element.id == id);
  }

  @override
  Future<void> deleteCompletedForDate(DateTime date) async {
    items.removeWhere(
      (element) =>
          element.completed &&
          element.startedAt.year == date.year &&
          element.startedAt.month == date.month &&
          element.startedAt.day == date.day,
    );
  }

  @override
  Future<List<SessionModel>> getAll() async {
    return [...items];
  }
}

class MemorySettingsRepository implements SettingsRepository {
  MemorySettingsRepository(this._settings);

  SettingsModel _settings;

  @override
  Future<SettingsModel> load() async => _settings;

  @override
  Future<void> save(SettingsModel settings) async {
    _settings = settings;
  }
}

class MemoryNotificationService extends NotificationService {
  bool dailyReminderCancelled = false;
  bool streakReminderCancelled = false;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDailyReminder(String time24h) async {}

  @override
  Future<void> cancelDailyReminder() async {
    dailyReminderCancelled = true;
  }

  @override
  Future<void> scheduleStreakAtRisk(String time24h) async {}

  @override
  Future<void> cancelStreakAtRisk() async {
    streakReminderCancelled = true;
  }

  @override
  Future<void> showSessionComplete({
    required String label,
    required int completedCount,
  }) async {}

  @override
  Future<void> showVesselFull() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MemorySessionRepository sessionRepository;
  late MemorySettingsRepository settingsRepository;
  late MemoryNotificationService notificationService;
  late ProviderContainer container;

  setUp(() {
    sessionRepository = MemorySessionRepository();
    settingsRepository = MemorySettingsRepository(SettingsModel.defaults());
    notificationService = MemoryNotificationService();

    container = ProviderContainer(
      overrides: [
        sessionRepositoryProvider.overrideWithValue(sessionRepository),
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('countdown decreases on each tick', () async {
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.startSession();

    final before = container.read(sessionControllerProvider).remainingSeconds;
    await controller.onTickForTest();
    final after = container.read(sessionControllerProvider).remainingSeconds;

    expect(after, before - 1);
  });

  test('complete session persists a completed item', () async {
    final controller = container.read(sessionControllerProvider.notifier);
    controller.state = controller.state.copyWith(totalSeconds: 1, remainingSeconds: 1);
    await controller.startSession();
    await controller.onTickForTest();

    final saved = await sessionRepository.getAll();
    expect(saved.length, 1);
    expect(saved.first.completed, true);
    expect(container.read(sessionControllerProvider).status.name, 'completed');
    expect(container.read(sessionControllerProvider).showCompletionOverlay, true);
  });

  test('flexible mode background pauses running session', () async {
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.startSession();
    controller.onBackgrounded();

    await Future<void>.delayed(Duration.zero);

    expect(container.read(sessionControllerProvider).status.name, 'paused');
  });

  test('strict mode background abandons running session', () async {
    await container.read(settingsControllerProvider.notifier).setStrictMode(true);

    final controller = container.read(sessionControllerProvider.notifier);
    await controller.startSession();
    controller.onBackgrounded();

    await Future<void>.delayed(Duration.zero);

    expect(container.read(sessionControllerProvider).status.name, 'abandoned');
  });

  test('vessel fill is derived from completed sessions today', () async {
    final now = DateTime.now();
    sessionRepository.items.add(
      SessionModel(
        id: '1',
        startedAt: now,
        plannedDurationSeconds: 1500,
        actualDurationSeconds: 1500,
        completed: true,
        label: 'A',
      ),
    );

    container.read(sessionControllerProvider.notifier).onForegrounded();
    await Future<void>.delayed(const Duration(milliseconds: 1));

    final state = container.read(sessionControllerProvider);
    expect(state.todayCompletedCount, 1);
    expect(state.vesselFillPct, closeTo(1 / 6, 0.001));
  });
}
