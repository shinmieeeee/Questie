import '../../models/subject_model.dart';
import '../../models/task_model.dart';
import '../../services/supabase_service.dart';

class SubjectDetailsController {
  final Subject subject;
  SubjectDetailsController(this.subject);

  List<Task> get subjectTasks =>
      app.tasks.where((t) => t.subject == subject.id).toList();

  int get completedCount => subjectTasks.where((t) => t.done).length;
  int get remainingCount => subjectTasks.length - completedCount;
  double get progress => app.progress(subjectTasks);
  List<Task> get upcomingTasks => subjectTasks.where((t) => !t.done).toList();
}