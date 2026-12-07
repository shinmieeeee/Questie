import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../create_group/create_group_screen.dart';
import '../group_quests/group_quests_screen.dart';
import '../join_group/join_group_screen.dart';
import 'widgets/empty_groups_view.dart';
import 'widgets/study_team_card.dart';

class MyGroupsScreen extends StatefulWidget {
  const MyGroupsScreen({super.key});

  @override
  State<MyGroupsScreen> createState() => _MyGroupsScreenState();
}

class _MyGroupsScreenState extends State<MyGroupsScreen> {
  @override
  void initState() {
    super.initState();
    app.refreshGroups();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final gs = app.groups;

        return page(
          context,
          'My Groups',
          [
            if (gs.isEmpty)
              const EmptyGroupsView()
            else ...[
              Center(
                  child: Text('Your study teams',
                      style: h1.copyWith(fontSize: 18))),
              const SizedBox(height: 12),
              for (final g in gs)
                StudyTeamCard(
                  group: g,
                  onTap: () => push(context, GroupQuestsScreen(group: g)),
                ),
            ],
            Btn('Create group', () => push(context, const CreateGroupScreen())),
            Btn(
              'Join with a group code',
              () => push(context, const JoinGroupScreen()),
              outline: true,
            ),
          ],
          automaticBack: false,
        );
      },
    );
  }
}