import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/hive_boxes.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/history_feature/application/history_controller.dart';
import 'features/history_feature/application/history_stats.dart';
import 'features/onboarding/presentation/bootstrap_screen.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/session/presentation/session_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'models/adapters/hive_adapters.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  registerHiveAdapters();
  await Future.wait([
    Hive.openBox<dynamic>(HiveBoxes.settingsBox),
    Hive.openBox<dynamic>(HiveBoxes.sessionsBox),
  ]);
  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(
    ProviderScope(
      overrides: [
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const FlowApp(),
    ),
  );
}

class FlowApp extends StatelessWidget {
  const FlowApp({super.key});

  static final GoRouter _router = GoRouter(
    initialLocation: '/bootstrap',
    routes: [
      GoRoute(
        path: '/bootstrap',
        builder: (context, state) => const BootstrapScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return _MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/session',
                builder: (context, state) => const SessionScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const _HistoryTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Flow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.light,
      routerConfig: _router,
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navBackground = isDark
        ? AppColors.darkSurfaceSoft
        : const Color(0xFFF5F8FE);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        decoration: BoxDecoration(
          color: navBackground.withValues(alpha: 0.96),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(
            color: isDark ? AppColors.darkLine : AppColors.flowBluePale,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x14004C8B).withValues(alpha: isDark ? 0.08 : 0.12),
              blurRadius: 28,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: NavigationBar(
            backgroundColor: Colors.transparent,
            indicatorColor: Colors.transparent,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.timer_outlined), label: 'Session'),
              NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'Insights'),
              NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryTabScreen extends ConsumerWidget {
  const _HistoryTabScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyControllerProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : const Color(0xFFF4F7FD),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Could not load insights: $error')),
        data: (grouped) {
          final stats = HistoryStats.fromGrouped(grouped);

          if (grouped.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.insights_outlined,
                      size: 42,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No insights yet',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Finish a few sessions and this page will fill with weekly depth, task streams, and trends.',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        AppColors.darkSurface,
                        AppColors.darkSurface,
                      ]
                    : const [
                        Color(0xFFF7FAFF),
                        Color(0xFFF2F6FC),
                        Color(0xFFF6F8FE),
                      ],
              ),
            ),
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  pinned: true,
                  elevation: 0,
                  toolbarHeight: 68,
                  backgroundColor: isDark
                      ? AppColors.darkSurface.withValues(alpha: 0.94)
                      : const Color(0xFFF7FAFF).withValues(alpha: 0.96),
                  surfaceTintColor: Colors.transparent,
                  title: Row(
                    children: [
                      const Icon(Icons.waves_rounded, color: AppColors.flowBlue, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Flow',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.flowBlue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      onPressed: () => context.go('/settings'),
                      icon: const Icon(Icons.settings_outlined, color: AppColors.flowBlue),
                    ),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 116),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _InsightsHeroCard(stats: stats),
                      const SizedBox(height: 16),
                      _WeeklyDepthCard(stats: stats),
                      const SizedBox(height: 16),
                      _WeekSnapshotCard(stats: stats),
                      const SizedBox(height: 16),
                      const _SectionHeader(
                        title: 'Task Streams',
                        actionLabel: 'View All',
                      ),
                      const SizedBox(height: 8),
                      ...stats.topTasks.map((task) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _TaskStreamCard(task: task),
                          )),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '"Like water, the focused mind finds its way around every obstacle."',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.56),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InsightsHeroCard extends StatelessWidget {
  const _InsightsHeroCard({required this.stats});

  final HistoryStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFEAF1FF),
            const Color(0xFFF4F7FF),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12004C8B),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 6,
            bottom: 10,
            child: Icon(
              Icons.water_rounded,
              size: 64,
              color: AppColors.flowBlue.withValues(alpha: 0.13),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Water Flow',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    stats.totalHours.toStringAsFixed(1),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: AppColors.flowBlue,
                      fontWeight: FontWeight.w800,
                      height: 0.88,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Hours',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.flowBlueMid.withValues(alpha: 0.58),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                stats.comparisonText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyDepthCard extends StatelessWidget {
  const _WeeklyDepthCard({required this.stats});

  final HistoryStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12004C8B),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Weekly Depth',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.flowBlue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.flowBluePale.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.flowBlueMid),
                    const SizedBox(width: 6),
                    Text(
                      'This Week',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.flowBlueMid.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final value = stats.thisWeekHours[index];
                final maxValue = stats.maxWeeklyHours <= 0 ? 1.0 : stats.maxWeeklyHours;
                final barFactor = (value / maxValue).clamp(0.12, 1.0);
                final isToday = index == stats.todayWeekIndex;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: 138 * barFactor,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F0FD),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: barFactor,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      color: isToday
                                          ? AppColors.flowBlue
                                          : AppColors.flowBlueMid.withValues(
                                              alpha: 0.72,
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          labels[index],
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? AppColors.flowBlue
                                : theme.colorScheme.outline,
                            fontWeight: isToday ? FontWeight.w800 : FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
  });

  final String title;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
              letterSpacing: 1.3,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          actionLabel,
          style: theme.textTheme.labelMedium?.copyWith(
            color: AppColors.flowBlue,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _WeekSnapshotCard extends StatelessWidget {
  const _WeekSnapshotCard({required this.stats});

  final HistoryStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10004C8B),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _SnapshotMetric(
              label: 'This Week',
              value: '${stats.completedThisWeek}',
              detail: 'sessions',
              theme: theme,
            ),
          ),
          Expanded(
            child: _SnapshotMetric(
              label: 'Longest',
              value: '${stats.longestSessionMinutes}',
              detail: 'minutes',
              theme: theme,
            ),
          ),
          Expanded(
            child: _SnapshotMetric(
              label: 'Streak',
              value: '${stats.currentStreakDays}',
              detail: 'days',
              theme: theme,
            ),
          ),
        ],
      ),
    );
  }
}

class _SnapshotMetric extends StatelessWidget {
  const _SnapshotMetric({
    required this.label,
    required this.value,
    required this.detail,
    required this.theme,
  });

  final String label;
  final String value;
  final String detail;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.72),
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: AppColors.flowBlue,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          detail,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.outline,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _TaskStreamCard extends StatelessWidget {
  const _TaskStreamCard({required this.task});

  final TaskFlowStat task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10004C8B),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F6FF),
              shape: BoxShape.circle,
            ),
            child: Icon(_iconForTask(task.label), color: AppColors.flowBlueMid),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${task.hours.toStringAsFixed(1)} Hours Flows',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.outline,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 54,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: task.share.clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: const Color(0xFFE9F1FD),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.flowBlue),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

IconData _iconForTask(String label) {
  final lower = label.toLowerCase();
  if (lower.contains('code')) {
    return Icons.code_rounded;
  }
  if (lower.contains('write') || lower.contains('draft')) {
    return Icons.edit_note_rounded;
  }
  if (lower.contains('research') || lower.contains('study')) {
    return Icons.school_rounded;
  }
  return Icons.waterfall_chart_rounded;
}
