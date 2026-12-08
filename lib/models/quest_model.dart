import '../theme/app_theme.dart';

class QuestTask {
  String id;
  String title;
  String who;
  String desc;
  DateTime due;
  int pri;
  bool done;
  bool paid;

  QuestTask(
      this.id,
      this.title,
      this.who,
      this.due, {
        this.desc = '',
        this.pri = 1,
        this.done = false,
        this.paid = false,
      });

  factory QuestTask.fromRow(Map<String, dynamic> m) => QuestTask(
    m['id'] as String,
    m['title'] as String,
    (m['assigned_to'] as String?) ?? '',
    pd(m['due_date']),
    desc: (m['description'] as String?) ?? '',
    pri: (m['priority'] as int?) ?? 1,
    done: (m['done'] as bool?) ?? false,
    paid: (m['paid'] as bool?) ?? false,
  );
}

class Quest {
  String id;
  String title;
  String desc;
  DateTime start;
  DateTime due;
  int pri;
  bool rewarded;
  bool archived;
  bool deleted;
  List<QuestTask> tasks;

  Quest(
      this.id,
      this.title,
      this.start,
      this.due, {
        this.desc = '',
        this.pri = 1,
        this.rewarded = false,
        this.archived = false,
        this.deleted = false,
        List<QuestTask>? tasks,
      }) : tasks = tasks ?? [];

  bool get complete => tasks.isNotEmpty && tasks.every((t) => t.done);
  double get progress =>
      tasks.isEmpty ? 0 : tasks.where((t) => t.done).length / tasks.length;

  factory Quest.fromRow(Map<String, dynamic> m) => Quest(
    m['id'] as String,
    m['title'] as String,
    pd(m['start_date']),
    pd(m['due_date']),
    desc: (m['description'] as String?) ?? '',
    pri: (m['priority'] as int?) ?? 1,
    rewarded: (m['rewarded'] as bool?) ?? false,
    archived: (m['archived'] as bool?) ?? false,
    deleted: (m['deleted'] as bool?) ?? false,
    tasks: [
      for (final x in (m['quest_tasks'] as List? ?? []))
        QuestTask.fromRow(Map<String, dynamic>.from(x as Map))
    ],
  );
}