enum SessionStatus {
  idle,
  running,
  paused,
  completed,
  abandoned,
}

class SessionState {
  const SessionState({
    required this.status,
    required this.totalSeconds,
    required this.remainingSeconds,
    required this.label,
    required this.strictMode,
    required this.isBusy,
    required this.todayCompletedCount,
    required this.sessionsPerVessel,
    required this.vesselFillPct,
    required this.showCompletionOverlay,
    required this.lastCompletedLabel,
    required this.lastCompletedCount,
  });

  final SessionStatus status;
  final int totalSeconds;
  final int remainingSeconds;
  final String label;
  final bool strictMode;
  final bool isBusy;
  final int todayCompletedCount;
  final int sessionsPerVessel;
  final double vesselFillPct;
  final bool showCompletionOverlay;
  final String lastCompletedLabel;
  final int lastCompletedCount;

  double get progress => 1 - (remainingSeconds / totalSeconds);

  SessionState copyWith({
    SessionStatus? status,
    int? totalSeconds,
    int? remainingSeconds,
    String? label,
    bool? strictMode,
    bool? isBusy,
    int? todayCompletedCount,
    int? sessionsPerVessel,
    double? vesselFillPct,
    bool? showCompletionOverlay,
    String? lastCompletedLabel,
    int? lastCompletedCount,
  }) {
    return SessionState(
      status: status ?? this.status,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      label: label ?? this.label,
      strictMode: strictMode ?? this.strictMode,
      isBusy: isBusy ?? this.isBusy,
      todayCompletedCount: todayCompletedCount ?? this.todayCompletedCount,
      sessionsPerVessel: sessionsPerVessel ?? this.sessionsPerVessel,
      vesselFillPct: vesselFillPct ?? this.vesselFillPct,
      showCompletionOverlay: showCompletionOverlay ?? this.showCompletionOverlay,
      lastCompletedLabel: lastCompletedLabel ?? this.lastCompletedLabel,
      lastCompletedCount: lastCompletedCount ?? this.lastCompletedCount,
    );
  }

  factory SessionState.initial() {
    return const SessionState(
      status: SessionStatus.idle,
      totalSeconds: 1500,
      remainingSeconds: 1500,
      label: 'Focus',
      strictMode: false,
      isBusy: false,
      todayCompletedCount: 0,
      sessionsPerVessel: 6,
      vesselFillPct: 0,
      showCompletionOverlay: false,
      lastCompletedLabel: 'Focus',
      lastCompletedCount: 0,
    );
  }
}
