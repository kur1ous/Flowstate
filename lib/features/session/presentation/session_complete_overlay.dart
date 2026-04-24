import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class SessionCompleteOverlay extends StatelessWidget {
  const SessionCompleteOverlay({
    super.key,
    required this.visible,
    required this.label,
    required this.completedCount,
    required this.sessionsPerVessel,
    required this.onDismiss,
    required this.onStartAnother,
  });

  final bool visible;
  final String label;
  final int completedCount;
  final int sessionsPerVessel;
  final VoidCallback onDismiss;
  final VoidCallback onStartAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        opacity: visible ? 1 : 0,
        child: Container(
          color: const Color(0xAAEDF4FF),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(24),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.92, end: visible ? 1 : 0.92),
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) {
              return Transform.scale(scale: scale, child: child);
            },
            child: Container(
              constraints: const BoxConstraints(maxWidth: 360),
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x18004C8B),
                    blurRadius: 36,
                    offset: Offset(0, 18),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFE7F2FF),
                          Color(0xFFBCDFFF),
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      size: 38,
                      color: AppColors.flowBlue,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Session Complete',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppColors.flowBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$completedCount of $sessionsPerVessel sessions complete today.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F7FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        sessionsPerVessel.clamp(1, 12),
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 180 + (index * 24)),
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index < completedCount
                                  ? AppColors.flowBlue
                                  : AppColors.flowBlueLight.withValues(alpha: 0.45),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onStartAnother,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start another'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: onDismiss,
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
