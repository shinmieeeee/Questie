import 'package:flutter/material.dart';
import '../../../models/title_achievement_model.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';
import '../../../widgets/xp_progress_bar.dart';

class TitleAchievementCard extends StatelessWidget {
  final TitleAchievement item;
  const TitleAchievementCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Card2(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: item.isUnlocked
                ? const Color(0xFFF2C466)
                : const Color(0xFFD9D3E0),
            child: Icon(
              item.isUnlocked ? Icons.star : Icons.lock_outline,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: b1),
                Text(item.description, style: s1),
                if (item.isUnlocked)
                  const Chip(
                    label: Text(
                      'Unlocked',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2D7A4A),
                      ),
                    ),
                    backgroundColor: Color(0xFFDFF3E6),
                    side: BorderSide.none,
                    padding: EdgeInsets.zero,
                  )
                else ...[
                  Pb(item.progress),
                  Text('${item.current} of ${item.target}', style: s1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}