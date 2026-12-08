import 'package:flutter/material.dart';
import '../../../models/group_model.dart';
import '../../../services/group_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';
import '../../../widgets/xp_progress_bar.dart';
import '../../quest_details/quest_details_screen.dart';

class GroupArchiveTab extends StatelessWidget {
  final Group group;
  const GroupArchiveTab({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final archivedQuests = group.archivedQuests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Archived Quests', style: b1),
        const SizedBox(height: 4),
        Text('Swipe right to restore • swipe left to delete', style: s1),
        const SizedBox(height: 8),
        if (archivedQuests.isEmpty)
          Text('No archived quests. Swipe right on any quest to archive it.', style: s1),
        for (final q in archivedQuests)
          Dismissible(
            key: Key('archived-${q.id}'),
            background: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.unarchive, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Restore', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
              return true;
            },
            onDismissed: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                await GroupService.unarchiveQuest(group, q);
                if (context.mounted) snack(context, 'Quest restored to active');
              } else {
                await GroupService.deleteQuest(group, q);
                if (context.mounted) snack(context, 'Quest moved to deleted');
              }
            },
            child: Card2(
              onTap: () => push(
                context,
                QuestDetailsScreen(group: group, quest: q),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(q.title, style: b1),
                        Text(
                          'Due ${fmt(q.due)} • ${q.tasks.where((t) => t.done).length} of ${q.tasks.length} tasks',
                          style: s1,
                        ),
                        Pb(q.progress),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.unarchive, color: pr),
                    tooltip: 'Unarchive',
                    onPressed: () async {
                      await GroupService.unarchiveQuest(group, q);
                      if (context.mounted) snack(context, 'Quest restored to active');
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: 'Move to Deleted',
                    onPressed: () async {
                      await GroupService.deleteQuest(group, q);
                      if (context.mounted) snack(context, 'Quest moved to deleted');
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
