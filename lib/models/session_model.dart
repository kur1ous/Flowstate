class SessionModel {
  const SessionModel({
    required this.id,
    required this.startedAt,
    required this.plannedDurationSeconds,
    required this.actualDurationSeconds,
    required this.completed,
    required this.label,
  });

  final String id;
  final DateTime startedAt;
  final int plannedDurationSeconds;
  final int actualDurationSeconds;
  final bool completed;
  final String label;
}
