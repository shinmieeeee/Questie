import '../../models/group_model.dart';
import '../../models/quest_model.dart';
import '../../models/task_model.dart';
import '../../services/supabase_service.dart';

class HomeController {
  String get greeting {
    final h = DateTime.now().hour;
    final period = h < 12
        ? 'morning'
        : h < 18
        ? 'afternoon'
        : 'evening';
    return 'Good $period, ${app.user}!';
  }

  List<(Group, Quest)> get activeQuests =>
      [for (final g in app.groups) for (final q in g.active) (g, q)];

  List<Task> get upcomingTasks => app.tasks.where((x) => !x.done).toList()
    ..sort((a, b) => a.due.compareTo(b.due));
}