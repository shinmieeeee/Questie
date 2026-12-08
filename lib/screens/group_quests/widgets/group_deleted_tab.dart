import 'package:flutter/material.dart';
import '../../../models/group_model.dart';
import '../../../models/quest_model.dart';
import '../../../services/group_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';
import '../../../widgets/xp_progress_bar.dart';
import '../../quest_details/quest_details_screen.dart';

class GroupDeletedTab extends StatelessWidget {
  final Group group;
  const GroupDeletedTab({super.key, required this.group});

  Future<bool> _confirmPermanentDelete(BuildContext context, Quest q) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Delete "${q.title}" permanently?'),
        content: const Text('This cannot be undone.'),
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
    final deletedQuests = group.deletedQuests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Deleted Quests', style: b1),
        const SizedBox(height: 4),
        Text('Swipe right to restore • swipe left to delete forever', style: s1),
        const SizedBox(height: 8),
        if (deletedQuests.isEmpty)
          Text('No deleted quests. Swipe left on any quest to delete it.', style: s1),
        for (final q in deletedQuests)
          Dismissible(
            key: Key('deleted-${q.id}'),
            background: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.restore, color: Colors.white),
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
                  Text('Delete forever', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  SizedBox(width: 8),
                  Icon(Icons.delete_forever, color: Colors.white),
                ],
              ),
            ),
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                return true;
              } else {
                return await _confirmPermanentDelete(context, q);
              }
            },
            onDismissed: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                await GroupService.restoreQuest(group, q);
                if (context.mounted) snack(context, 'Quest restored');
              } else {
                await GroupService.permanentDeleteQuest(group, q);
                if (context.mounted) snack(context, 'Quest permanently deleted');
              }
            },
            child: Card2(
              color: Colors.grey.shade100,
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
                        Text(q.title, style: b1.copyWith(color: Colors.grey.shade700)),
                        Text(
                          'Due ${fmt(q.due)} • ${q.tasks.where((t) => t.done).length} of ${q.tasks.length} tasks',
                          style: s1,
                        ),
                        Pb(q.progress),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.restore, color: pr),
                    tooltip: 'Restore',
                    onPressed: () async {
                      await GroupService.restoreQuest(group, q);
                      if (context.mounted) snack(context, 'Quest restored');
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    tooltip: 'Delete Permanently',
                    onPressed: () async {
                      final confirm = await _confirmPermanentDelete(context, q);
                      if (confirm) {
                        await GroupService.permanentDeleteQuest(group, q);
                        if (context.mounted) snack(context, 'Quest permanently deleted');
                      }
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
