import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/quest_model.dart';
import '../../services/group_service.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../calendar/calendar_screen.dart';
import '../level_up/level_up_screen.dart';
import '../quest_details/quest_details_screen.dart';
import '../settings/settings_screen.dart';
import '../task_details/task_details_screen.dart';
import 'home_controller.dart';
import 'widgets/coming_up_tile.dart';
import 'widgets/ongoing_quest_tile.dart';
import 'widgets/pet_summary_card.dart';
import 'widgets/todays_focus_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showNotificationsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setState) {
          final now = app.today;
          final missed = app.tasks.where((t) => !t.done && day(t.due).isBefore(now)).toList();
          final dueToday = app.tasks.where((t) => !t.done && day(t.due).isAtSameMomentAs(now)).toList();
          final dueTomorrow = app.tasks.where((t) => !t.done && day(t.due).difference(now).inDays == 1).toList();

          final groupAssigned = <(Group, Quest, QuestTask)>[];
          for (final g in app.groups) {
            for (final q in g.quests) {
              for (final t in q.tasks) {
                if (!t.done && t.who == app.uid) {
                  groupAssigned.add((g, q, t));
                }
              }
            }
          }

          final hasNoNotifications =
              missed.isEmpty && dueToday.isEmpty && dueTomorrow.isEmpty && groupAssigned.isEmpty;

          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.notifications_none, color: pr),
                const SizedBox(width: 8),
                const Text('Notifications'),
              ],
            ),
            content: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasNoNotifications)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'No missed tasks, group assignments, or items due tomorrow! 🎉',
                            style: s1,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    if (groupAssigned.isNotEmpty) ...[
                      Text('Group Tasks Assigned to You', style: b1.copyWith(color: pr)),
                      const SizedBox(height: 8),
                      for (final entry in groupAssigned)
                        Card2(
                          child: Row(
                            children: [
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async {
                                  final lvlUp = await GroupService.toggleQuestTask(
                                      entry.$1, entry.$2, entry.$3);
                                  if (context.mounted && lvlUp) {
                                    showLevelUpDialog(context);
                                  }
                                  setState(() {});
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 2),
                                  child: check(entry.$3.done, () {}),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    Navigator.pop(dialogCtx);
                                    push(
                                      context,
                                      QuestDetailsScreen(
                                          group: entry.$1, quest: entry.$2),
                                    );
                                  },
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.$3.title,
                                        style: b1.copyWith(
                                          decoration: entry.$3.done
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: entry.$3.done ? sub : null,
                                        ),
                                      ),
                                      Text(
                                        'Assigned in ${entry.$1.name} • ${rel(entry.$3.due)}',
                                        style: s1,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  entry.$1.name,
                                  style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: pr),
                                ),
                                backgroundColor: soft,
                                side: BorderSide.none,
                                padding: EdgeInsets.zero,
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                    if (missed.isNotEmpty) ...[
                      Text('Missed / Overdue', style: b1.copyWith(color: const Color(0xFFD32F2F))),
                      const SizedBox(height: 8),
                      for (final task in missed)
                        ComingUpTile(
                          task: task,
                          onTap: () {
                            Navigator.pop(dialogCtx);
                            push(context, TaskDetailsScreen(task: task));
                          },
                          onToggle: () {
                            toggleTask(context, task);
                            setState(() {});
                          },
                        ),
                      const SizedBox(height: 16),
                    ],
                    if (dueToday.isNotEmpty) ...[
                      Text('Due Today', style: b1),
                      const SizedBox(height: 8),
                      for (final task in dueToday)
                        ComingUpTile(
                          task: task,
                          onTap: () {
                            Navigator.pop(dialogCtx);
                            push(context, TaskDetailsScreen(task: task));
                          },
                          onToggle: () {
                            toggleTask(context, task);
                            setState(() {});
                          },
                        ),
                      const SizedBox(height: 16),
                    ],
                    if (dueTomorrow.isNotEmpty) ...[
                      Text('Due Tomorrow', style: b1),
                      const SizedBox(height: 8),
                      for (final task in dueTomorrow)
                        ComingUpTile(
                          task: task,
                          onTap: () {
                            Navigator.pop(dialogCtx);
                            push(context, TaskDetailsScreen(task: task));
                          },
                          onToggle: () {
                            toggleTask(context, task);
                            setState(() {});
                          },
                        ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final controller = HomeController();
        final activeQuests = controller.activeQuests;
        final upcoming = controller.upcomingTasks;

        return Scaffold(
          body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                Image.asset('assets/icons/logo.png', height: 40),
                const Spacer(),
                Stack(
                  children: [
                    IconButton(
                      onPressed: () {
                        app.markNotificationsRead();
                        _showNotificationsDialog(context);
                      },
                      icon: const Icon(Icons.notifications_none, color: pr),
                    ),
                    if (app.hasUnreadNotifications)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                IconButton(
                  onPressed: () => push(context, const SettingsScreen()),
                  icon: const Icon(Icons.settings_outlined, color: pr),
                ),
              ],
            ),
            Text(controller.greeting, style: h1.copyWith(fontSize: 26)),
            Text('Every little step counts. ♡', style: s1),
            const SizedBox(height: 12),
            PetSummaryCard(),
            TodaysFocusCard(),
            Text('Ongoing Quests', style: b1),
            const SizedBox(height: 8),
            if (activeQuests.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('No quests yet — create a group to start one.', style: s1),
              ),
            for (final entry in activeQuests.take(2))
              OngoingQuestTile(
                group: entry.$1,
                quest: entry.$2,
                onTap: () => push(
                  context,
                  QuestDetailsScreen(group: entry.$1, quest: entry.$2),
                ),
              ),
            Row(
              children: [
                Text('Coming Up', style: b1),
                const Spacer(),
                GestureDetector(
                  onTap: () => push(context, const CalendarScreen()),
                  child: Text('View Calendar ›', style: s1),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final task in upcoming.take(2))
              Dismissible(
                key: ValueKey(task.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: pr,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Mark as completed',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.check, color: Colors.white),
                    ],
                  ),
                ),
                onDismissed: (_) => toggleTask(context, task),
                child: ComingUpTile(
                  task: task,
                  onTap: () => push(context, TaskDetailsScreen(task: task)),
                  onToggle: () => toggleTask(context, task),
                ),
              ),
          ],
        ),
      ),
    );
      },
    );
  }
}