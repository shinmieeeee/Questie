import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/quest_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import '../../widgets/xp_progress_bar.dart';
import 'assign_task_controller.dart';

class AssignTaskScreen extends StatefulWidget {
  final Group group;
  final Quest quest;

  const AssignTaskScreen({
    super.key,
    required this.group,
    required this.quest,
  });

  @override
  State<AssignTaskScreen> createState() => _AssignTaskScreenState();
}

class _AssignTaskScreenState extends State<AssignTaskScreen> {
  late final controller =
  AssignTaskController(widget.group.id, widget.quest.id);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (_, _) {
        final g = controller.group;
        if (g == null) return gone(context);
        final q = controller.quest;
        if (q == null) return gone(context);

        controller.ensureDefaults(g, q);

        return page(
          context,
          'Assign Task',
          [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: soft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ASSIGNING TO QUEST', style: s1.copyWith(fontSize: 9)),
                        Text(q.title, style: b1),
                        Text('${g.name} • ${g.members.length} members', style: s1),
                      ],
                    ),
                  ),
                  const CompanionHeaderCats(height: 40),
                ],
              ),
            ),
            lbl('Task title *'),
            TextField(
              controller: controller.titleController,
              decoration: dec('e.g. Design slides'),
            ),
            lbl('Description'),
            TextField(
              controller: controller.descController,
              maxLines: 3,
              decoration: dec('What needs to be done?'),
            ),
            lbl('Assign to *'),
            DropdownButtonFormField<String>(
              initialValue: controller.assigneeId,
              decoration: dec(''),
              items: [
                for (final m in g.members)
                  DropdownMenuItem(value: m.id, child: Text(m.name)),
              ],
              onChanged: controller.setAssignee,
            ),
            lbl('Due date *'),
            dateTile(context, controller.dueDate!, controller.setDueDate),
            lbl('Priority'),
            Seg(
              const ['Low', 'Medium', 'High'],
              controller.priority,
              controller.setPriority,
            ),
            Card2(
              color: soft,
              child: Row(
                children: [
                  const Icon(Icons.star_outline, color: pr),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quest rewards', style: b1),
                        Text('Earned upon task completion', style: s1),
                      ],
                    ),
                  ),
                  Text('+40 XP', style: b1),
                ],
              ),
            ),
            CheckboxListTile(
              value: controller.notifyMember,
              onChanged: (v) => controller.setNotify(v ?? true),
              activeColor: pr,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text('Notify assigned member', style: s1),
            ),
          ],
          bottom: Btn('Save assignment', () => controller.save(context, q)),
        );
      },
    );
  }
}