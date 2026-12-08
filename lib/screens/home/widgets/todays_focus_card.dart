import 'package:flutter/material.dart';
import '../../../services/supabase_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';
import '../../../widgets/xp_progress_bar.dart';
import '../../tasks/tasks_screen.dart';

class TodaysFocusCard extends StatelessWidget {
  const TodaysFocusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = app.tasks;
    final done = tasks.where((x) => x.done).length;
    return Card2(
      onTap: () => push(context, const TasksScreen()),
      child: Column(
        children: [
          Row(
            children: [
              const IconBox(Icon(Icons.event_available, color: pr)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today’s focus',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    Text('$done of ${tasks.length} tasks completed', style: s1),
                  ],
                ),
              ),
              Text('${(app.progress(tasks) * 100).round()}%', style: b1),
            ],
          ),
          Pb(app.progress(tasks)),
        ],
      ),
    );
  }
}