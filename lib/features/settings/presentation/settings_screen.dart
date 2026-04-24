import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/settings_model.dart';
import '../../session/application/session_controller.dart';
import '../application/settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsControllerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Could not load settings: $error')),
        data: (settings) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                floating: true,
                elevation: 0,
                toolbarHeight: 64,
                backgroundColor: Colors.white.withValues(alpha: 0.94),
                surfaceTintColor: Colors.transparent,
                title: Row(
                  children: [
                    const Icon(Icons.waves_rounded, color: AppColors.flowBlue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Settings',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.flowBlue,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    onPressed: () => context.go('/session'),
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF9AA9BE)),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 116),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const _ProfileCard(),
                    const SizedBox(height: 20),
                    const _SectionLabel('Account'),
                    _WhitePanel(
                      child: Column(
                        children: const [
                          _NavRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Personal Information',
                          ),
                          _DividerInset(),
                          _NavRow(
                            icon: Icons.lock_outline_rounded,
                            label: 'Security & Password',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const _SectionLabel('Timer Preferences'),
                    _WhitePanel(
                      child: Column(
                        children: [
                          _ProgressPreference(
                            label: 'Focus Duration',
                            valueLabel: '${settings.sessionDurationMinutes} min',
                            progress: (settings.sessionDurationMinutes / 60).clamp(0.08, 1.0),
                            color: AppColors.flowBlue,
                            onTap: () => _showDurationPicker(context, ref, settings.sessionDurationMinutes),
                          ),
                          const SizedBox(height: 18),
                          _ProgressPreference(
                            label: 'Break Time',
                            valueLabel: settings.strictMode ? '0 min' : '5 min',
                            progress: settings.strictMode ? 0.0 : 0.2,
                            color: AppColors.flowBlueMid,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Break presets are not implemented in Milestone 1 yet.'),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const _SectionLabel('Visuals'),
                    _WhitePanel(
                      child: Column(
                        children: [
                          _ToggleRow(
                            icon: Icons.dark_mode_outlined,
                            label: 'Dark Mode',
                            value: false,
                            onChanged: (_) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Light mode is currently locked for this build.'),
                                ),
                              );
                            },
                          ),
                          const _DividerInset(),
                          _VisualStylePicker(
                            selectedStyle: settings.vesselStyle,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Only the bowl/serene style is available in Milestone 1.'),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const _SectionLabel('Notifications'),
                    _WhitePanel(
                      child: Column(
                        children: [
                          _ToggleRow(
                            icon: Icons.notifications_none_rounded,
                            label: 'Timer Alerts',
                            value: settings.notificationsEnabled,
                            onChanged: (value) async {
                              final allowed = value
                                  ? await ref
                                      .read(notificationServiceProvider)
                                      .requestPermission()
                                  : true;
                              if (!allowed) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Notification permission was not granted.'),
                                    ),
                                  );
                                }
                                return;
                              }

                              final updated =
                                  settings.copyWith(notificationsEnabled: value);
                              await ref
                                  .read(settingsControllerProvider.notifier)
                                  .save(updated);
                              await _syncDailyReminder(ref, updated);
                            },
                          ),
                          const _DividerInset(),
                          _NavRow(
                            icon: Icons.schedule_rounded,
                            label: 'Daily Reminder',
                            trailing: Text(
                              settings.dailyReminderTime ?? 'Not set',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: AppColors.flowBlue,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: const TimeOfDay(hour: 9, minute: 0),
                              );
                              if (picked == null) {
                                return;
                              }
                              final value =
                                  '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                              final updated =
                                  settings.copyWith(dailyReminderTime: value);
                              await ref
                                  .read(settingsControllerProvider.notifier)
                                  .save(updated);
                              await _syncDailyReminder(ref, updated);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) {
                            return AlertDialog(
                              title: const Text('Reset today\'s vessel?'),
                              content: const Text(
                                'This removes completed sessions from today so your vessel returns to 0%.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(dialogContext).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.of(dialogContext).pop(true),
                                  child: const Text('Reset'),
                                ),
                              ],
                            );
                          },
                        );

                        if (confirm == true) {
                          await ref.read(sessionControllerProvider.notifier).resetTodayVessel();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Today\'s vessel reset.')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reset today\'s vessel'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(58),
                        foregroundColor: AppColors.flowBlue,
                        side: BorderSide(color: AppColors.flowBlue.withValues(alpha: 0.18)),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Authentication is not part of Milestone 1.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Log Out'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(60),
                        foregroundColor: const Color(0xFFBA1A1A),
                        side: BorderSide(color: const Color(0xFFBA1A1A).withValues(alpha: 0.18)),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showDurationPicker(
    BuildContext context,
    WidgetRef ref,
    int selected,
  ) async {
    final result = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          top: false,
          child: ListView(
            shrinkWrap: true,
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.lineLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              for (int minutes = 5; minutes <= 90; minutes += 5)
                ListTile(
                  title: Text('$minutes minutes'),
                  trailing: minutes == selected
                      ? const Icon(Icons.check_rounded, color: AppColors.flowBlue)
                      : null,
                  onTap: () => Navigator.of(context).pop(minutes),
                ),
            ],
          ),
        );
      },
    );

    if (result == null) {
      return;
    }

    final current = ref.read(settingsControllerProvider).value;
    if (current == null) {
      return;
    }

    await ref.read(settingsControllerProvider.notifier).save(
          current.copyWith(sessionDurationMinutes: result),
        );
    ref.read(sessionControllerProvider.notifier).applyDurationMinutes(result);
  }

  Future<void> _syncDailyReminder(WidgetRef ref, SettingsModel settings) async {
    final notifications = ref.read(notificationServiceProvider);
    if (!settings.notificationsEnabled) {
      await notifications.cancelDailyReminder();
      await notifications.cancelStreakAtRisk();
      return;
    }

    final reminderTime = settings.dailyReminderTime;
    if (reminderTime == null || reminderTime.isEmpty) {
      await notifications.cancelDailyReminder();
      return;
    }

    await notifications.scheduleDailyReminder(reminderTime);
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12004C8B),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFDCEBFF),
                  Color(0xFFBFD9FB),
                ],
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              'AJ',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.flowBlue,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Alex Johnson',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                'Professional Plan',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const Spacer(),
          const Icon(Icons.edit_note_rounded, color: AppColors.flowBlue),
        ],
      ),
    );
  }
}

class _WhitePanel extends StatelessWidget {
  const _WhitePanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12004C8B),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF9AA9BE)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFCFD8E4),
                ),
          ],
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF9AA9BE)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.flowBlue,
            activeTrackColor: AppColors.flowBluePale,
          ),
        ],
      ),
    );
  }
}

class _ProgressPreference extends StatelessWidget {
  const _ProgressPreference({
    required this.label,
    required this.valueLabel,
    required this.progress,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String valueLabel;
  final double progress;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                Text(
                  valueLabel,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.flowBlue,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: const Color(0xFFE9F1FD),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisualStylePicker extends StatelessWidget {
  const _VisualStylePicker({
    required this.selectedStyle,
    required this.onTap,
  });

  final String selectedStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop_outlined, color: Color(0xFF9AA9BE)),
              const SizedBox(width: 16),
              Text(
                'River Animation Style',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StyleChip(
                  label: 'Serene',
                  selected: selectedStyle == 'bowl',
                  gradient: const [
                    AppColors.flowBlue,
                    Color(0xFF9BC8FF),
                  ],
                  onTap: onTap,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StyleChip(
                  label: 'Vivid',
                  selected: false,
                  gradient: const [
                    Color(0xFF247BCC),
                    Color(0xFF77BCFF),
                  ],
                  onTap: onTap,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StyleChip(
                  label: 'Minimal',
                  selected: false,
                  gradient: const [
                    Color(0xFF9EABB8),
                    Color(0xFFD9E1EA),
                  ],
                  onTap: onTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StyleChip extends StatelessWidget {
  const _StyleChip({
    required this.label,
    required this.selected,
    required this.gradient,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final List<Color> gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF0F6FF) : const Color(0xFFF7F9FD),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.flowBlue : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradient,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: selected
                        ? AppColors.flowBlue
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DividerInset extends StatelessWidget {
  const _DividerInset();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 18),
      child: Divider(height: 1, color: Color(0xFFE9F1FD)),
    );
  }
}
