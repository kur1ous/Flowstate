import '../core/constants/app_constants.dart';

class SettingsModel {
  SettingsModel({
    required this.sessionDurationMinutes,
    required this.sessionsPerVessel,
    required this.strictMode,
    required this.soundEnabled,
    required this.vesselStyle,
    required this.notificationsEnabled,
    required this.dailyReminderTime,
    required this.onboardingComplete,
  });

  final int sessionDurationMinutes;
  final int sessionsPerVessel;
  final bool strictMode;
  final bool soundEnabled;
  final String vesselStyle;
  final bool notificationsEnabled;
  final String? dailyReminderTime;
  final bool onboardingComplete;

  factory SettingsModel.defaults() {
    return SettingsModel(
      sessionDurationMinutes: AppConstants.defaultSessionDurationMinutes,
      sessionsPerVessel: AppConstants.defaultSessionsPerVessel,
      strictMode: false,
      soundEnabled: true,
      vesselStyle: 'bowl',
      notificationsEnabled: false,
      dailyReminderTime: null,
      onboardingComplete: false,
    );
  }

  SettingsModel copyWith({
    int? sessionDurationMinutes,
    int? sessionsPerVessel,
    bool? strictMode,
    bool? soundEnabled,
    String? vesselStyle,
    bool? notificationsEnabled,
    String? dailyReminderTime,
    bool? onboardingComplete,
  }) {
    return SettingsModel(
      sessionDurationMinutes:
          sessionDurationMinutes ?? this.sessionDurationMinutes,
      sessionsPerVessel: sessionsPerVessel ?? this.sessionsPerVessel,
      strictMode: strictMode ?? this.strictMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vesselStyle: vesselStyle ?? this.vesselStyle,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      dailyReminderTime: dailyReminderTime ?? this.dailyReminderTime,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }
}
