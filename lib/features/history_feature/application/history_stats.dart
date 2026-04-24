import '../../../models/session_model.dart';

class HistoryStats {
  HistoryStats({
    required this.totalHours,
    required this.thisWeekHours,
    required this.lastWeekHours,
    required this.maxWeeklyHours,
    required this.todayWeekIndex,
    required this.longestSessionMinutes,
    required this.currentStreakDays,
    required this.completedThisWeek,
    required this.topTasks,
    required this.comparisonText,
  });

  final double totalHours;
  final List<double> thisWeekHours;
  final List<double> lastWeekHours;
  final double maxWeeklyHours;
  final int todayWeekIndex;
  final int longestSessionMinutes;
  final int currentStreakDays;
  final int completedThisWeek;
  final List<TaskFlowStat> topTasks;
  final String comparisonText;

  factory HistoryStats.fromGrouped(Map<DateTime, List<SessionModel>> grouped) {
    final now = DateTime.now();
    final allSessions = grouped.values.expand((sessions) => sessions).toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));

    final totalSeconds = allSessions.fold<int>(
      0,
      (sum, session) => sum + session.actualDurationSeconds,
    );

    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: now.weekday - 1));
    final previousWeekStart = weekStart.subtract(const Duration(days: 7));

    final thisWeekHours = List<double>.filled(7, 0);
    final lastWeekHours = List<double>.filled(7, 0);
    final taskTotals = <String, int>{};
    final completedDates = <DateTime>{};
    var longestSessionSeconds = 0;
    var completedThisWeek = 0;

    for (final session in allSessions) {
      final started = session.startedAt.toLocal();
      final day = DateTime(started.year, started.month, started.day);
      final seconds = session.actualDurationSeconds;

      if (seconds > longestSessionSeconds) {
        longestSessionSeconds = seconds;
      }

      final rawLabel = session.label.trim();
      final label = rawLabel.isEmpty ? 'Focus Session' : rawLabel;
      taskTotals[label] = (taskTotals[label] ?? 0) + seconds;

      if (session.completed) {
        completedDates.add(day);
      }

      if (!day.isBefore(weekStart) &&
          day.isBefore(weekStart.add(const Duration(days: 7)))) {
        thisWeekHours[started.weekday - 1] += seconds / 3600;
        if (session.completed) {
          completedThisWeek += 1;
        }
      }

      if (!day.isBefore(previousWeekStart) && day.isBefore(weekStart)) {
        lastWeekHours[started.weekday - 1] += seconds / 3600;
      }
    }

    final sortedTasks = taskTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxTaskSeconds = sortedTasks.isEmpty ? 1 : sortedTasks.first.value;
    final thisWeekTotal = thisWeekHours.fold<double>(0, (sum, value) => sum + value);
    final lastWeekTotal = lastWeekHours.fold<double>(0, (sum, value) => sum + value);

    return HistoryStats(
      totalHours: totalSeconds / 3600,
      thisWeekHours: thisWeekHours,
      lastWeekHours: lastWeekHours,
      maxWeeklyHours: thisWeekHours.reduce((a, b) => a > b ? a : b),
      todayWeekIndex: now.weekday - 1,
      longestSessionMinutes: (longestSessionSeconds / 60).round(),
      currentStreakDays: _calculateStreak(completedDates, today),
      completedThisWeek: completedThisWeek,
      topTasks: sortedTasks.take(3).map((entry) {
        return TaskFlowStat(
          label: entry.key,
          hours: entry.value / 3600,
          share: entry.value / maxTaskSeconds,
        );
      }).toList(),
      comparisonText: _buildComparisonText(thisWeekTotal, lastWeekTotal),
    );
  }

  static int _calculateStreak(Set<DateTime> completedDates, DateTime today) {
    var streak = 0;
    var cursor = today;

    while (completedDates.contains(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  static String _buildComparisonText(double thisWeek, double lastWeek) {
    if (thisWeek <= 0 && lastWeek <= 0) {
      return 'No measurable flow yet this week. Complete a session to start building depth.';
    }
    if (lastWeek <= 0) {
      return 'Your focus flow is building for the first tracked week.';
    }

    final delta = ((thisWeek - lastWeek) / lastWeek) * 100;
    final rounded = delta.abs().round();

    if (rounded == 0) {
      return 'Your focus flow is holding steady compared with last week.';
    }

    if (delta > 0) {
      return 'Your focus flow is $rounded% deeper than last week.';
    }

    return 'Your focus flow is $rounded% lighter than last week.';
  }
}

class TaskFlowStat {
  const TaskFlowStat({
    required this.label,
    required this.hours,
    required this.share,
  });

  final String label;
  final double hours;
  final double share;
}
