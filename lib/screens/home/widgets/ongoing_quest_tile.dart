import 'package:flutter/material.dart';
import '../../../models/group_model.dart';
import '../../../models/quest_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';
import '../../../widgets/xp_progress_bar.dart';

class OngoingQuestTile extends StatelessWidget {
  final Group group;
  final Quest quest;
  final VoidCallback onTap;

  const OngoingQuestTile({
    super.key,
    required this.group,
    required this.quest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card2(
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              const IconBox(Icon(Icons.group_outlined, color: pr)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(quest.title, style: b1),
                    Text('Group Quest • ${group.name}', style: s1),
                  ],
                ),
              ),
              Text(
                '${quest.tasks.where((t) => t.done).length}/${quest.tasks.length} tasks',
                style: s1,
              ),
            ],
          ),
          Pb(quest.progress),
        ],
      ),
    );
  }
}