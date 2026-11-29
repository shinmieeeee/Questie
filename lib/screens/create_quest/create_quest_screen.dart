import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import '../../widgets/xp_progress_bar.dart';
import 'create_quest_controller.dart';

class CreateQuestScreen extends StatefulWidget {
  final Group group;
  const CreateQuestScreen({super.key, required this.group});

  @override
  State<CreateQuestScreen> createState() => _CreateQuestScreenState();
}

class _CreateQuestScreenState extends State<CreateQuestScreen> {
  late final controller = CreateQuestController(widget.group.id);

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

        return page(
          context,
          'Create Quest',
          [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: soft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Adventure awaits!', style: b1),
                        Text('Plan a shared goal and grow together.', style: s1),
                      ],
                    ),
                  ),
                  const CompanionHeaderCats(height: 40),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Card2(
              child: Row(
                children: [
                  const Icon(Icons.group_outlined, color: pr),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Creating a quest for', style: s1),
                      Text(g.name, style: b1),
                    ],
                  ),
                ],
              ),
            ),
            lbl('Quest title *'),
            TextField(
              controller: controller.titleController,
              decoration: dec('e.g. AppDev Presentation'),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      lbl('Start date'),
                      dateTile(context, controller.startDate, controller.setStart),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      lbl('Due date'),
                      dateTile(context, controller.dueDate, controller.setDue),
                    ],
                  ),
                ),
              ],
            ),
            lbl('Description'),
            TextField(
              controller: controller.descController,
              maxLines: 3,
              decoration: dec('e.g. Prepare slides presentation'),
            ),
            lbl('Priority'),
            Seg(
              const ['Low', 'Medium', 'High'],
              controller.priority,
              controller.setPriority,
            ),
            Card2(
              color: soft,
              child: Column(
                children: [
                  Text('Quest completion rewards', style: b1),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: reward('+100 XP', 'Group companion')),
                      const SizedBox(width: 10),
                      Expanded(child: reward('+30 coins', 'Your coins')),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Rewards unlock after the quest is completed.', style: s1),
                ],
              ),
            ),
          ],
          bottom: Btn('Create quest', () => controller.save(context, g)),
        );
      },
    );
  }
}