import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../settings/application/settings_controller.dart';
import '../application/session_controller.dart';
import '../application/session_state.dart';
import 'session_complete_overlay.dart';
import 'widgets/progress_dots.dart';
import 'widgets/session_controls.dart';
import 'widgets/timer_display.dart';

class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen({super.key});

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _labelController;
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _labelController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sessionControllerProvider);
    final settings = ref.watch(settingsControllerProvider).value;

    ref.listen(settingsControllerProvider, (_, next) {
      final updated = next.value;
      if (updated == null) {
        return;
      }

      final controller = ref.read(sessionControllerProvider.notifier);
      controller.applyDurationMinutes(updated.sessionDurationMinutes);
      controller.applySessionsPerVessel(updated.sessionsPerVessel);
      controller.applyStrictMode(updated.strictMode);
    });

    if (_labelController.text != state.label) {
      _labelController.value = TextEditingValue(
        text: state.label,
        selection: TextSelection.collapsed(offset: state.label.length),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceLight,
      body: Stack(
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF8FBFF),
                  Color(0xFFF3F8FD),
                  Color(0xFFF8F9FF),
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                children: [
                  _TopBar(
                    onMenuTap: () => context.go('/history'),
                    onSettingsTap: () => context.go('/settings'),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: _ModeChip(strictMode: state.strictMode),
                  ),
                  const SizedBox(height: 28),
                  _RiverHero(
                    animation: _waveController,
                    timerText: TimerDisplay.clockText(state.remainingSeconds),
                    statusText: _heroStatusText(state.status),
                    progress: state.progress,
                  ),
                  const SizedBox(height: 26),
                  _TaskCard(
                    controller: _labelController,
                    onChanged: ref.read(sessionControllerProvider.notifier).updateLabel,
                  ),
                  const SizedBox(height: 20),
                  ProgressDots(
                    completed: state.todayCompletedCount,
                    total: state.sessionsPerVessel,
                  ),
                  const SizedBox(height: 22),
                  SessionControls(
                    status: state.status,
                    strictMode: settings?.strictMode ?? false,
                    onToggleStrictMode: (value) {
                      ref.read(settingsControllerProvider.notifier).setStrictMode(value);
                    },
                  ),
                ],
              ),
            ),
          ),
          SessionCompleteOverlay(
            visible: state.showCompletionOverlay,
            label: state.lastCompletedLabel,
            completedCount: state.lastCompletedCount,
            sessionsPerVessel: state.sessionsPerVessel,
            onDismiss: ref.read(sessionControllerProvider.notifier).dismissCompletionOverlay,
            onStartAnother: () async {
              final controller = ref.read(sessionControllerProvider.notifier);
              controller.dismissCompletionOverlay();
              await controller.startSession();
            },
          ),
        ],
      ),
    );
  }

  String _heroStatusText(SessionStatus status) {
    switch (status) {
      case SessionStatus.running:
        return 'Flowing';
      case SessionStatus.paused:
        return 'Paused';
      case SessionStatus.completed:
        return 'Complete';
      case SessionStatus.abandoned:
        return 'Reset';
      case SessionStatus.idle:
        return 'Ready';
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onMenuTap,
    required this.onSettingsTap,
  });

  final VoidCallback onMenuTap;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12004C8B),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          _TopIconButton(
            icon: Icons.menu_rounded,
            onTap: onMenuTap,
          ),
          const SizedBox(width: 6),
          Text(
            'Flow',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.flowBlue,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const Spacer(),
          _TopIconButton(
            icon: Icons.settings_outlined,
            onTap: onSettingsTap,
          ),
        ],
      ),
    );
  }
}

class _TopIconButton extends StatelessWidget {
  const _TopIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Ink(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.flowBluePale.withValues(alpha: 0.7),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.flowBlue),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({required this.strictMode});

  final bool strictMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.lineLight),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14004C8B),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 18, color: AppColors.flowBlue),
          const SizedBox(width: 8),
          Text(
            strictMode ? 'Focus • Strict' : 'Focus',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.flowBlue,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: AppColors.flowBlue,
          ),
        ],
      ),
    );
  }
}

class _RiverHero extends StatelessWidget {
  const _RiverHero({
    required this.animation,
    required this.timerText,
    required this.statusText,
    required this.progress,
  });

  final Animation<double> animation;
  final String timerText;
  final String statusText;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(36),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.0),
                    AppColors.flowBluePale.withValues(alpha: 0.16),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: SizedBox(
                  height: 168,
                  width: double.infinity,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _WaveLayer(
                        animation: animation,
                        baseline: 68,
                        waveHeight: 30,
                        color: AppColors.flowBlueLight,
                        speedFactor: 0.45,
                        opacity: 0.6,
                      ),
                      _WaveLayer(
                        animation: animation,
                        baseline: 78,
                        waveHeight: 30,
                        color: const Color(0xFF5DA9FE),
                        speedFactor: 0.8,
                        opacity: 0.72,
                      ),
                      _WaveLayer(
                        animation: animation,
                        baseline: 92,
                        waveHeight: 20,
                        color: AppColors.flowBlue,
                        speedFactor: 1.2,
                        opacity: 1,
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0),
                                Colors.white.withValues(alpha: 0.16),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00FFFFFF),
                    Color(0x08FFFFFF),
                  ],
                ),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TimerDisplay(seconds: null, textOverride: timerText),
              const SizedBox(height: 10),
              Text(
                statusText.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.flowBlue.withValues(alpha: 0.55),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                    ),
              ),
            ],
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: AppColors.flowBlueLight.withValues(alpha: 0.35),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.flowBlue),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveLayer extends StatelessWidget {
  const _WaveLayer({
    required this.animation,
    required this.baseline,
    required this.color,
    required this.speedFactor,
    required this.opacity,
    required this.waveHeight,
  });

  final Animation<double> animation;
  final double baseline;
  final Color color;
  final double speedFactor;
  final double opacity;
  final double waveHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = constraints.maxWidth;

        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final shift = (animation.value * speedFactor) % 1;

            return Transform.translate(
              offset: Offset(-tileWidth * shift, 0),
              child: OverflowBox(
                minWidth: tileWidth * 2,
                maxWidth: tileWidth * 2,
                alignment: Alignment.bottomLeft,
                child: SizedBox(
                  width: tileWidth * 2,
                  height: constraints.maxHeight,
                  child: Row(
                    children: [
                      _WaveTile(
                        width: tileWidth,
                        height: constraints.maxHeight,
                        baseline: baseline,
                        waveHeight: waveHeight,
                        color: color.withValues(alpha: opacity),
                      ),
                      _WaveTile(
                        width: tileWidth,
                        height: constraints.maxHeight,
                        baseline: baseline,
                        waveHeight: waveHeight,
                        color: color.withValues(alpha: opacity),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _WaveTile extends StatelessWidget {
  const _WaveTile({
    required this.width,
    required this.height,
    required this.baseline,
    required this.waveHeight,
    required this.color,
  });

  final double width;
  final double height;
  final double baseline;
  final double waveHeight;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _WavePainter(
        baseline: baseline,
        waveHeight: waveHeight,
        color: color,
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter({
    required this.baseline,
    required this.waveHeight,
    required this.color,
  });

  final double baseline;
  final double waveHeight;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(0, baseline);
    final cycleWidth = size.width / 4;
    final crestY = baseline - waveHeight;
    final troughY = baseline + waveHeight;

    for (int index = 0; index < 4; index += 1) {
      final startX = cycleWidth * index;
      final midX = startX + (cycleWidth / 2);
      final endX = startX + cycleWidth;

      path.cubicTo(
        midX,
        crestY,
        midX,
        troughY,
        endX,
        baseline,
      );
    }

    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final paint = Paint()..color = color;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) {
    return oldDelegate.baseline != baseline ||
        oldDelegate.waveHeight != waveHeight ||
        oldDelegate.color != color;
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.flowBluePale.withValues(alpha: 0.55)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14004C8B),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current Task',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textMutedLight,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: 'What are you focusing on?',
              suffixIcon: const Icon(
                Icons.edit_outlined,
                color: Color(0xFF9AB3CC),
              ),
              filled: true,
              fillColor: const Color(0xFFF6FAFE),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(
                  color: AppColors.flowBlueLight,
                  width: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
