import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../services/supabase_service.dart';
import '../../services/task_service.dart';

class AddTaskController extends ChangeNotifier {
  final Task? editTask;
  late final TextEditingController titleController =
  TextEditingController(text: editTask?.title);
  late final TextEditingController noteController =
  TextEditingController(text: editTask?.note);

  late int subjectId = editTask?.subject ??
      (app.subjects.isEmpty ? 0 : app.subjects.first.id);
  late int priority = editTask?.priority ?? 1;
  late DateTime dueDate =
      editTask?.due ?? app.today.add(const Duration(days: 1));

  AddTaskController({this.editTask});

  void setSubject(int id) {
    subjectId = id;
    notifyListeners();
  }

  void setPriority(int pri) {
    priority = pri;
    notifyListeners();
  }

  void setDueDate(DateTime date) {
    dueDate = date;
    notifyListeners();
  }

  void save(BuildContext context) {
    if (titleController.text.trim().isEmpty) return;
    final e = editTask;
    if (e != null) {
      TaskService.updateTask(
        e,
        title: titleController.text.trim(),
        subject: subjectId,
        due: dueDate,
        priority: priority,
        note: noteController.text.trim(),
      );
    } else {
      TaskService.addTask(
        Task(
          DateTime.now().millisecondsSinceEpoch,
          titleController.text.trim(),
          subjectId,
          dueDate,
          priority: priority,
          note: noteController.text.trim(),
        ),
      );
    }
    Navigator.pop(context);
  }

  @override
  void dispose() {
    titleController.dispose();
    noteController.dispose();
    super.dispose();
  }
}