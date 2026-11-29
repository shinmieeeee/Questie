import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';

class TasksController extends ChangeNotifier {
  int selectedTab = 0;

  void setTab(int index) {
    selectedTab = index;
    notifyListeners();
  }

  List<Task> get filteredTasks =>
      app.tasks.where((t) => selectedTab == 0 || (selectedTab == 2) == t.done).toList();

  List<Task> get todayTasks =>
      filteredTasks.where((t) => !day(t.due).isAfter(app.today)).toList();

  List<Task> get weekTasks =>
      filteredTasks.where((t) => day(t.due).isAfter(app.today)).toList();
}