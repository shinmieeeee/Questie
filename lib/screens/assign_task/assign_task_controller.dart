import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/quest_model.dart';
import '../../services/group_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/companion_header_cats.dart';

class AssignTaskController extends ChangeNotifier {
  final String groupId;
  final String questId;
  final titleController = TextEditingController();
  final descController = TextEditingController();

  String? assigneeId;
  DateTime? dueDate;
  int priority = 1;
  bool notifyMember = true;

  AssignTaskController(this.groupId, this.questId);

  Group? get group => app.group(groupId);
  Quest? get quest {
    final g = group;
    return g == null ? null : app.questOf(g, questId);
  }

  void ensureDefaults(Group g, Quest q) {
    assigneeId ??= g.members.any((m) => m.id == app.uid)
        ? app.uid
        : (g.members.isNotEmpty ? g.members.first.id : app.uid);
    dueDate ??= q.due;
  }

  void setAssignee(String? id) {
    assigneeId = id;
    notifyListeners();
  }

  void setDueDate(DateTime d) {
    dueDate = d;
    notifyListeners();
  }

  void setPriority(int pri) {
    priority = pri;
    notifyListeners();
  }

  void setNotify(bool val) {
    notifyMember = val;
    notifyListeners();
  }

  Future<void> save(BuildContext context, Quest q) async {
    if (titleController.text.trim().isEmpty) {
      snack(context, 'Please enter a task title');
      return;
    }
    try {
      await GroupService.addQuestTask(
        q,
        titleController.text.trim(),
        assigneeId!,
        dueDate!,
        descController.text.trim(),
        priority,
      );
      if (context.mounted) Navigator.pop(context);
    } catch (_) {
      if (context.mounted) {
        snack(context, 'Could not save the task. Check your connection.');
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    super.dispose();
  }
}