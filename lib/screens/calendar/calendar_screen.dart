import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../task_details/task_details_screen.dart';
import 'calendar_controller.dart';
import 'widgets/monthly_calendar_grid.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final controller = CalendarController();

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
        final tasks = controller.tasksForSelectedDate;
        return page(context, 'Calendar', [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: controller.prevMonth,
                icon: const Icon(Icons.chevron_left, color: pr),
              ),
              Text(
                '${months[controller.currentMonth.month - 1]} ${controller.currentMonth.year}',
                style: h1.copyWith(fontSize: 16),
              ),
              IconButton(
                onPressed: controller.nextMonth,
                icon: const Icon(Icons.chevron_right, color: pr),
              ),
            ],
          ),
          MonthlyCalendarGrid(
            month: controller.currentMonth,
            selectedDate: controller.selectedDate,
            onSelectDate: controller.selectDate,
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  fmt(controller.selectedDate),
                  style: b1.copyWith(fontSize: 16),
                ),
              ),
              Text('${tasks.length} tasks', style: s1),
            ],
          ),
          const SizedBox(height: 8),
          for (final t in tasks)
            Card2(
              onTap: () => push(context, TaskDetailsScreen(task: t)),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette[
                      app.sub(t.subject).color.clamp(0, palette.length - 1)],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(t.title, style: b1)),
                  Icon(Icons.chevron_right, color: sub),
                ],
              ),
            ),
          if (tasks.isEmpty) Text('Nothing planned ♡', style: s1),
        ]);
      },
    );
  }
}