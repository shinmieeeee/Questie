import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../services/group_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/companion_header_cats.dart';

class CreateQuestController extends ChangeNotifier {
  final String groupId;
  final titleController = TextEditingController();
  final descController = TextEditingController();

  DateTime startDate = app.today;
  DateTime dueDate = app.today.add(const Duration(days: 7));
  int priority = 1;

  CreateQuestController(this.groupId);

  Group? get group => app.group(groupId);

  void setStart(DateTime d) {
    startDate = d;
    notifyListeners();
  }

  void setDue(DateTime d) {
    dueDate = d;
    notifyListeners();
  }

  void setPriority(int pri) {
    priority = pri;
    notifyListeners();
  }

  Future<void> save(BuildContext context, Group g) async {
    if (titleController.text.trim().isEmpty) {
      snack(context, 'Please enter a quest title');
      return;
    }
    try {
      await GroupService.addQuest(
        g,
        titleController.text.trim(),
        descController.text.trim(),
        startDate,
        dueDate,
        priority,
      );
      if (context.mounted) Navigator.pop(context);
    } catch (_) {
      if (context.mounted) {
        snack(context, 'Could not create the quest. Check your connection.');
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