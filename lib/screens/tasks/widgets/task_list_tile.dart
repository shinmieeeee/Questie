import 'package:flutter/material.dart';
import '../../../models/task_model.dart';
import '../../../services/supabase_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';

class TaskListTile extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const TaskListTile({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card2(
      onTap: onTap,
      child: Row(
        children: [
          check(task.done, onToggle),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: b1),
                Text(app.sub(task.subject).code, style: s1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}