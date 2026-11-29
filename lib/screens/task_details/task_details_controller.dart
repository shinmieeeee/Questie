import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../services/task_service.dart';
import '../../widgets/companion_header_cats.dart';
import '../add_task/add_task_screen.dart';

class TaskDetailsController {
  final Task task;
  TaskDetailsController(this.task);

  void edit(BuildContext context) => push(context, AddTaskScreen(edit: task));

  void delete(BuildContext context) {
    TaskService.deleteTask(task);
    Navigator.pop(context);
  }

  void toggleComplete(BuildContext context) => toggleTask(context, task);
}