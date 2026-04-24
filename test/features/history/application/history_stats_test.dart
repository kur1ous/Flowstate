import 'package:flutter_test/flutter_test.dart';

import 'package:flowstate/features/history_feature/application/history_stats.dart';
import 'package:flowstate/models/session_model.dart';

void main() {
  test('history stats calculate weekly totals, streak, and top tasks', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 9);
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));
    final lastWeek = today.subtract(const Duration(days: 7));

    final grouped = <DateTime, List<SessionModel>>{
      DateTime(today.year, today.month, today.day): [
        SessionModel(
          id: '1',
          startedAt: today,
          plannedDurationSeconds: 1500,
          actualDurationSeconds: 1500,
          completed: true,
          label: 'Deep Work',
        ),
      ],
      DateTime(yesterday.year, yesterday.month, yesterday.day): [
        SessionModel(
          id: '2',
          startedAt: yesterday,
          plannedDurationSeconds: 1800,
          actualDurationSeconds: 1800,
          completed: true,
          label: 'Deep Work',
        ),
      ],
      DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day): [
        SessionModel(
          id: '3',
          startedAt: twoDaysAgo,
          plannedDurationSeconds: 1200,
          actualDurationSeconds: 1200,
          completed: true,
          label: 'Writing',
        ),
      ],
      DateTime(lastWeek.year, lastWeek.month, lastWeek.day): [
        SessionModel(
          id: '4',
          startedAt: lastWeek,
          plannedDurationSeconds: 900,
          actualDurationSeconds: 900,
          completed: false,
          label: 'Review',
        ),
      ],
    };

    final stats = HistoryStats.fromGrouped(grouped);

    expect(stats.totalHours, closeTo((1500 + 1800 + 1200 + 900) / 3600, 0.001));
    expect(stats.completedThisWeek, 3);
    expect(stats.longestSessionMinutes, 30);
    expect(stats.currentStreakDays, 3);
    expect(stats.topTasks.first.label, 'Deep Work');
    expect(stats.topTasks.first.hours, closeTo((1500 + 1800) / 3600, 0.001));
    expect(stats.thisWeekHours.fold<double>(0, (sum, value) => sum + value), greaterThan(0));
    expect(stats.comparisonText, isNotEmpty);
  });
}
