import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';

class CalendarController extends ChangeNotifier {
  late DateTime currentMonth = DateTime(app.today.year, app.today.month);
  late DateTime selectedDate = app.today;

  void prevMonth() {
    currentMonth = DateTime(currentMonth.year, currentMonth.month - 1);
    notifyListeners();
  }

  void nextMonth() {
    currentMonth = DateTime(currentMonth.year, currentMonth.month + 1);
    notifyListeners();
  }

  void selectDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  List<Task> get tasksForSelectedDate =>
      app.tasks.where((t) => day(t.due) == selectedDate).toList();
}