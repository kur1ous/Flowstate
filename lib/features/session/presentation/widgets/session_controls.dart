import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../application/session_controller.dart';
import '../../application/session_state.dart';

class SessionControls extends ConsumerWidget {
  const SessionControls({
    super.key,
    required this.status,
    required this.strictMode,
    required this.onToggleStrictMode,
  });

  final SessionStatus status;
  final bool strictMode;
  final ValueChanged<bool> onToggleStrictMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(sessionControllerProvider.notifier);

    late String primaryLabel;
    late IconData primaryIcon;
    late VoidCallback primaryAction;

    switch (status) {
      case SessionStatus.running:
        primaryLabel = 'Pause Focus Session';
        primaryIcon = Icons.pause_rounded;
        primaryAction = () => controller.pauseSession();
        break;
      case SessionStatus.paused:
        primaryLabel = 'Resume Focus Session';
        primaryIcon = Icons.play_arrow_rounded;
        primaryAction = () => controller.resumeSession();
        break;
      case SessionStatus.completed:
      case SessionStatus.abandoned:
      case SessionStatus.idle:
        primaryLabel = 'Start Focus Session';
        primaryIcon = Icons.play_arrow_rounded;
        primaryAction = () => controller.startSession();
        break;
    }

    final showAbandon = status == SessionStatus.running || status == SessionStatus.paused;
    final secondaryLabel = showAbandon
        ? 'Abandon Session'
        : (strictMode ? 'Strict Mode On' : 'Flexible Mode');
    final secondaryIcon =
        showAbandon ? Icons.close_rounded : Icons.coffee_outlined;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: primaryAction,
            icon: Icon(primaryIcon, size: 22),
            label: Text(primaryLabel),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.flowBlue,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(60),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: showAbandon
                ? () => controller.abandonSession()
                : () => onToggleStrictMode(!strictMode),
            icon: Icon(secondaryIcon, size: 21),
            label: Text(secondaryLabel),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.flowBlue,
              backgroundColor: Colors.white,
              minimumSize: const Size.fromHeight(60),
              side: const BorderSide(color: AppColors.lineLight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
