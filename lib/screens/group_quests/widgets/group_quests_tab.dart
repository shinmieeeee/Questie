import 'package:flutter/material.dart';
import '../../../models/group_model.dart';
import '../../../models/quest_model.dart';
import '../../../services/group_service.dart';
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

  Future<bool> _confirmDelete(BuildContext context, Quest q) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Delete "${q.title}"?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final activeQuests = group.liveQuests;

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
        if (activeQuests.isEmpty)
          Text('No quests yet. Create your first one!', style: s1),
        for (final q in activeQuests)
          Dismissible(
            key: Key(q.id),
            background: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.archive, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Archive', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            secondaryBackground: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  SizedBox(width: 8),
                  Icon(Icons.delete, color: Colors.white),
                ],
              ),
            ),
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                return true;
              } else {
                return await _confirmDelete(context, q);
              }
            },
            onDismissed: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                await GroupService.archiveQuest(group, q);
                if (context.mounted) snack(context, 'Quest archived');
              } else {
                await GroupService.deleteQuest(group, q);
                if (context.mounted) snack(context, 'Quest moved to deleted');
              }
            },
            child: Card2(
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
          ),
        Btn(
          'Create quest',
          () => push(context, CreateQuestScreen(group: group)),
        ),
      ],
    );
  }
}
