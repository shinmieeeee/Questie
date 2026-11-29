import 'package:flutter/material.dart';
import '../../../models/group_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';
import '../../../widgets/questie_primary_button.dart';
import '../../../widgets/xp_progress_bar.dart';
import '../../create_quest/create_quest_screen.dart';
import '../../group_pet_room/group_pet_room_screen.dart';
import '../../quest_details/quest_details_screen.dart';

class GroupQuestsTab extends StatelessWidget {
  final Group group;
  const GroupQuestsTab({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card2(
          onTap: () => push(context, GroupPetRoomScreen(group: group)),
          child: Row(
            children: [
              Image.asset(group.pet, height: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${group.petName} • Level ${group.lvl}', style: b1),
                    Pb(group.xp / 500),
                    Text('${group.xp} / 500 XP', style: s1),
                  ],
                ),
              ),
            ],
          ),
        ),
        Text('Quests', style: b1),
        const SizedBox(height: 8),
        if (group.quests.isEmpty)
          Text('No quests yet. Create your first one!', style: s1),
        for (final q in group.quests)
          Card2(
            color: q.complete ? null : soft,
            onTap: () => push(
              context,
              QuestDetailsScreen(group: group, quest: q),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(q.title, style: b1)),
                    if (q.complete)
                      const Icon(Icons.emoji_events, color: Color(0xFFF2C466)),
                  ],
                ),
                Text(
                  'Due ${fmt(q.due)} • ${q.tasks.where((t) => t.done).length} of ${q.tasks.length} tasks',
                  style: s1,
                ),
                Pb(q.progress),
              ],
            ),
          ),
        Btn(
          'Create quest',
              () => push(context, CreateQuestScreen(group: group)),
        ),
      ],
    );
  }
}