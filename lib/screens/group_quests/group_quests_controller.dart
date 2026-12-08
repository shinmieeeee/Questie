import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../services/group_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/companion_header_cats.dart';

class GroupQuestsController extends ChangeNotifier {
  final String groupId;
  int selectedTab = 0; // 0: Quests, 1: Archive, 2: Deleted, 3: Members, 4: Progress

  GroupQuestsController(this.groupId);

  Group? get group => app.group(groupId);

  void setTab(int index) {
    selectedTab = index;
    notifyListeners();
  }

  Future<void> refresh() => app.refreshGroups();

  Future<void> confirmAndLeave(BuildContext context, Group g) async {
    await showDialog(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Leave ${g.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(d);
              try {
                await GroupService.leaveGroup(g);
                if (context.mounted) Navigator.pop(context);
              } catch (_) {
                if (context.mounted) snack(context, 'Could not leave the group');
              }
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }
}
