import 'package:flutter/material.dart';
import '../../../models/task_model.dart';
import '../../../services/supabase_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';

class ComingUpTile extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;

  const ComingUpTile({
    super.key,
    required this.task,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUrgent = day(task.due).difference(app.today).inDays <= 1;
    return Card2(
      onTap: onTap,
      child: Row(
        children: [
          const IconBox(Icon(Icons.description_outlined, color: pr, size: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: b1),
                Text(fmt(task.due), style: s1),
              ],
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