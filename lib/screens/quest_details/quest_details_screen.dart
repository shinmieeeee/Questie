import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/quest_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import '../../widgets/xp_progress_bar.dart';
import '../assign_task/assign_task_screen.dart';
import 'quest_details_controller.dart';

class QuestDetailsScreen extends StatelessWidget {
  final Group group;
  final Quest quest;

  const QuestDetailsScreen({
    super.key,
    required this.group,
    required this.quest,
  });

  @override
  Widget build(BuildContext context) {
    final controller = QuestDetailsController(group.id, quest.id);

    return ListenableBuilder(
      listenable: app,
      builder: (_, _) {
        final g = controller.group;
        if (g == null) return gone(context);
        final q = controller.quest;
        if (q == null) return gone(context);

        return page(
          context,
          'Quest Details',
          [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: soft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: pr,
                    child: Icon(Icons.description_outlined, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(q.title, style: b1.copyWith(fontSize: 16)),
                        Text('Due: ${fmt(q.due)}', style: s1),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text('Progress', style: b1)),
                Icon(
                  Icons.emoji_events,
                  color: q.complete ? const Color(0xFFF2C466) : line,
                ),
              ],
            ),
            Text(
              '${q.tasks.where((t) => t.done).length} of ${q.tasks.length} tasks completed',
              style: s1,
            ),
            Pb(q.progress),
            if (q.desc.isNotEmpty) ...[
              lbl('Description'),
              Text(q.desc, style: s1),
            ],
            lbl('Tasks'),
            if (q.tasks.isEmpty)
              Text('No tasks yet. Assign the first one!', style: s1),
            for (final t in q.tasks)
              Card2(
                child: Row(
                  children: [
                    check(
                      t.done,
                          () => controller.toggleQuestTask(context, g, q, t),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.title, style: b1),
                          Text(
                            '${t.who == app.uid ? 'You' : g.nameOf(t.who)} • ${t.done ? 'Completed' : 'To do'} • ${rel(t.due)}',
                            style: s1,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          bottom: Btn(
            'Assign task',
                () => push(context, AssignTaskScreen(group: g, quest: q)),
          ),
        );
      },
    );
  }
}