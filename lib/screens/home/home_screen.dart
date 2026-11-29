import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../calendar/calendar_screen.dart';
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

  @override
  Widget build(BuildContext context) {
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
                IconButton(
                  onPressed: () => push(context, const CalendarScreen()),
                  icon: const Icon(Icons.notifications_none, color: pr),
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
            const PetSummaryCard(),
            const TodaysFocusCard(),
            Row(
              children: [
                Text('Ongoing Quests', style: b1),
                const Spacer(),
                Text('View All ›', style: s1),
              ],
            ),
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
              ComingUpTile(
                task: task,
                onTap: () => push(context, TaskDetailsScreen(task: task)),
              ),
          ],
        ),
      ),
    );
  }
}