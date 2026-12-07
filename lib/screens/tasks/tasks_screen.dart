import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../add_task/add_task_screen.dart';
import '../subjects/subjects_screen.dart';
import '../task_details/task_details_screen.dart';
import 'tasks_controller.dart';
import 'widgets/task_filter_tabs.dart';
import 'widgets/task_list_tile.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final controller = TasksController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([app, controller]),
      builder: (_, _) {
        final today = controller.todayTasks;
        final week = controller.weekTasks;
        return page(
          context,
          'Tasks',
          [
            TaskFilterTabs(
              selectedIndex: controller.selectedTab,
              onChanged: controller.setTab,
            ),
            Text('Today', style: b1),
            const SizedBox(height: 8),
            for (final t in today)
              TaskListTile(
                task: t,
                onTap: () => push(context, TaskDetailsScreen(task: t)),
                onToggle: () => toggleTask(context, t),
              ),
            const SizedBox(height: 6),
            Text('This week', style: b1),
            const SizedBox(height: 8),
            for (final t in week)
              TaskListTile(
                task: t,
                onTap: () => push(context, TaskDetailsScreen(task: t)),
                onToggle: () => toggleTask(context, t),
              ),
            if (today.isEmpty && week.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(child: Text('Nothing here yet ♡', style: s1)),
              ),
          ],
          action: TextButton(
            onPressed: () => push(context, const SubjectsScreen()),
            child: Text('Subjects', style: b1),
          ),
          fab: FloatingActionButton(
            backgroundColor: pr,
            shape: const CircleBorder(),
            onPressed: () => push(context, const AddTaskScreen()),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }
}