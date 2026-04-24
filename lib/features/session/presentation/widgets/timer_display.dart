import 'package:flutter/material.dart';

import '../../../../core/utils/duration_utils.dart';

class TimerDisplay extends StatelessWidget {
  const TimerDisplay({
    super.key,
    this.seconds,
    this.textOverride,
  });

  final int? seconds;
  final String? textOverride;

  static String clockText(int seconds) => formatAsClock(seconds);

  @override
  Widget build(BuildContext context) {
    final text = textOverride ?? clockText(seconds ?? 0);

    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 64,
        height: 1,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: Color(0xFF185FA5),
        fontFeatures: [FontFeature.tabularFigures()],
        shadows: [
          Shadow(
            color: Color(0xCCFFFFFF),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
    );
  }
}
