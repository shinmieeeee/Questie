import '../models/subject_model.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';
import 'pet_service.dart';
import 'supabase_service.dart';

class TaskService {
  static bool toggleTask(Task t) {
    t.done = !t.done;
    var levelledUp = false;
    if (t.done && !t.paid) {
      t.paid = true;
      if (!day(t.due).isBefore(app.today)) app.early++;
      levelledUp = PetService.gainXp(40);
    }
    app.notifyListeners();
    return levelledUp;
  }

  static void addTask(Task task) => app.change(() {
        app.tasks.add(task);
        app.resetNotificationsRead();
      });

  static void updateTask(
      Task target, {
        required String title,
        required int subject,
        required DateTime due,
        required int priority,
        required String note,
      }) {
    app.change(() {
      target.title = title;
      target.subject = subject;
      target.due = due;
      target.priority = priority;
      target.note = note;
    });
  }

  static void deleteTask(Task task) => app.change(() => app.tasks.remove(task));

  /// NEW: Removes the subject and every task that belongs to it.
  static void deleteSubject(Subject subject) {
    app.change(() {
      app.tasks.removeWhere((t) => t.subject == subject.id);
      app.subjects.removeWhere((s) => s.id == subject.id);
    });
  }

  static void addSubject(String code, String name, int color) {
    app.change(
          () => app.subjects.add(
        Subject(DateTime.now().millisecondsSinceEpoch, code, name, color),
      ),
    );
  }
}