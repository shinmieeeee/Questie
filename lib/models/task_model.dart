import '../theme/app_theme.dart';

class Task {
  int id;
  int subject;
  int priority;
  String title;
  String note;
  DateTime due;
  bool done;
  bool paid;

  Task(
      this.id,
      this.title,
      this.subject,
      this.due, {
        this.priority = 1,
        this.note = '',
        this.done = false,
        this.paid = false,
      });

  Map<String, dynamic> row(String uid) => {
    'id': id,
    'owner_id': uid,
    'subject_id': subject,
    'title': title,
    'note': note,
    'priority': priority,
    'due_date': ds(due),
    'done': done,
    'paid': paid,
  };

  factory Task.fromRow(Map<String, dynamic> m) => Task(
    m['id'] as int,
    m['title'] as String,
    (m['subject_id'] as int?) ?? 0,
    pd(m['due_date']),
    priority: (m['priority'] as int?) ?? 1,
    note: (m['note'] as String?) ?? '',
    done: (m['done'] as bool?) ?? false,
    paid: (m['paid'] as bool?) ?? false,
  );
}