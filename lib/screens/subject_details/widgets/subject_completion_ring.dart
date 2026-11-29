import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';

class SubjectCompletionRing extends StatelessWidget {
  final double progress;
  final int completedCount;
  final int remainingCount;

  const SubjectCompletionRing({
    super.key,
    required this.progress,
    required this.completedCount,
    required this.remainingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 84,
          height: 84,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 9,
                backgroundColor: soft,
                color: pr,
              ),
              Center(child: Text('${(progress * 100).round()}%', style: b1)),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Card2(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('● $completedCount completed', style: s1),
                const SizedBox(height: 6),
                Text('○ $remainingCount remaining', style: s1),
              ],
            ),
          ),
        ),
      ],
    );
  }
}