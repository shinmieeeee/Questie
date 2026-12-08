import 'package:flutter/material.dart';
import '../../../models/task_model.dart';
import '../../../services/supabase_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';

class ComingUpTile extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const ComingUpTile({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isUrgent = day(task.due).difference(app.today).inDays <= 1;
    return Card2(
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: check(task.done, onToggle),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: b1.copyWith(
                      decoration: task.done ? TextDecoration.lineThrough : null,
                      color: task.done ? sub : null,
                    ),
                  ),
                  Text(fmt(task.due), style: s1),
                ],
              ),
            ),
          ),
          Chip(
            label: Text(
              rel(task.due),
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
            ),
            backgroundColor: isUrgent ? const Color(0xFFFBE0E3) : soft,
            side: BorderSide.none,
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}