import 'package:flutter/material.dart';
import '../../../services/supabase_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';

class MonthlyCalendarGrid extends StatelessWidget {
  final DateTime month;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;

  const MonthlyCalendarGrid({
    super.key,
    required this.month,
    required this.selectedDate,
    required this.onSelectDate,
  });

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final lead = first.weekday % 7;

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final d in const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'])
          Center(child: Text(d, style: b1.copyWith(fontSize: 12))),
        for (var i = 0; i < lead; i++) const SizedBox(),
        for (var d = 1; d <= daysInMonth; d++)
          Builder(builder: (_) {
            final date = DateTime(month.year, month.month, d);
            final on = date == selectedDate;
            final has = app.tasks.any((t) => day(t.due) == date);
            return GestureDetector(
              onTap: () => onSelectDate(date),
              child: Container(
                margin: const EdgeInsets.all(4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on ? pr : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$d',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: on ? Colors.white : ink,
                      ),
                    ),
                    if (has)
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: on ? Colors.white : pr2,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}