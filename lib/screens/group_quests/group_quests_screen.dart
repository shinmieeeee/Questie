import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/xp_progress_bar.dart';
import 'group_quests_controller.dart';
import 'widgets/group_archive_tab.dart';
import 'widgets/group_deleted_tab.dart';
import 'widgets/group_members_tab.dart';
import 'widgets/group_progress_tab.dart';
import 'widgets/group_quests_tab.dart';

class GroupQuestsScreen extends StatefulWidget {
  final Group group;
  const GroupQuestsScreen({super.key, required this.group});

  @override
  State<GroupQuestsScreen> createState() => _GroupQuestsScreenState();
}

class _GroupQuestsScreenState extends State<GroupQuestsScreen> {
  late final controller = GroupQuestsController(widget.group.id);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([app, controller]),
      builder: (_, _) {
        final g = controller.group;
        if (g == null) return gone(context);

        return page(
          context,
          'Group Quests',
          [
            Card2(
              child: Row(
                children: [
                  const IconBox(Icon(Icons.group_outlined, color: pr, size: 18)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.name, style: b1),
                      Text('${g.members.length} members', style: s1),
                    ],
                  ),
                ],
              ),
            ),
            Seg(
              const ['Quests', 'Archive', 'Deleted', 'Members', 'Progress'],
              controller.selectedTab,
              controller.setTab,
            ),
            if (controller.selectedTab == 0) GroupQuestsTab(group: g),
            if (controller.selectedTab == 1) GroupArchiveTab(group: g),
            if (controller.selectedTab == 2) GroupDeletedTab(group: g),
            if (controller.selectedTab == 3) GroupMembersTab(group: g),
            if (controller.selectedTab == 4) GroupProgressTab(group: g),
          ],
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: controller.refresh,
                icon: const Icon(Icons.refresh, color: pr),
              ),
              TextButton(
                onPressed: () => controller.confirmAndLeave(context, g),
                child: Text('Leave', style: s1),
              ),
            ],
          ),
        );
      },
    );
  }
}
