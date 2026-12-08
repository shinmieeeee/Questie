import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import '../../widgets/xp_progress_bar.dart';
import 'task_details_controller.dart';

class TaskDetailsScreen extends StatelessWidget {
  final Task task;
  const TaskDetailsScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final controller = TaskDetailsController(task);
    return ListenableBuilder(
      listenable: app,
      builder: (_, _) => page(
        context,
        'Task Details',
        [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: task.done ? pr : pr2,
                  child: const Icon(Icons.check, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(task.title, style: h1.copyWith(fontSize: 17)),
                      Text(
                        '${fmt(task.due)} · ${app.sub(task.subject).code.isNotEmpty ? app.sub(task.subject).code : app.sub(task.subject).name}',
                        style: s1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          lbl('Description'),
          Card2(
            child: Text(
              task.note.isEmpty ? '—' : task.note,
              style: s1.copyWith(color: ink),
            ),
          ),
          lbl('Due date'),
          Card2(
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, color: pr, size: 18),
                const SizedBox(width: 10),
                Text(fmt(task.due), style: b1),
              ],
            ),
          ),
          lbl('Priority'),
          Seg(const ['Low', 'Medium', 'High'], task.priority, (_) {}),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => controller.edit(context),
                child: Text('Edit task', style: s1),
              ),
              Text('•', style: s1),
              TextButton(
                onPressed: () => controller.delete(context),
                child: Text('Delete task', style: s1),
              ),
            ],
          ),
        ],
        bottom: Btn(
          task.done ? 'Mark as to do' : 'Mark as complete',
              () => controller.toggleComplete(context),
        ),
      ),
    );
  }
}