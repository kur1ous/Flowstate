import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ProgressDots extends StatelessWidget {
  const ProgressDots({
    super.key,
    required this.completed,
    required this.total,
  });

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          children: List.generate(total, (index) {
            final isDone = index < completed;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: isDone ? AppColors.flowBlue : AppColors.lineLight,
                shape: BoxShape.circle,
                boxShadow: isDone
                    ? const [
                        BoxShadow(
                          color: Color(0x33185FA5),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        Text(
          '$completed of $total sessions completed',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMutedLight,
              ),
        ),
      ],
    );
  }
}
