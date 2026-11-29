import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/xp_progress_bar.dart';
import '../create_group/create_group_screen.dart';
import '../group_pet_room/group_pet_room_screen.dart';
import '../group_quests/group_quests_screen.dart';
import '../join_group/join_group_screen.dart';
import 'my_groups_controller.dart';
import 'widgets/empty_groups_view.dart';
import 'widgets/study_team_card.dart';

class MyGroupsScreen extends StatelessWidget {
  const MyGroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MyGroupsController();
    final gs = controller.groups;

    return page(
      context,
      'My Groups',
      [
        if (gs.isEmpty)
          const EmptyGroupsView()
        else ...[
          const Center(child: CompanionHeaderCats(height: 70)),
          const SizedBox(height: 8),
          Center(child: Text('Your study teams', style: h1.copyWith(fontSize: 18))),
          const SizedBox(height: 12),
          for (final g in gs)
            StudyTeamCard(
              group: g,
              onTap: () => push(context, GroupQuestsScreen(group: g)),
            ),
          for (final g in gs)
            Card2(
              onTap: () => push(context, GroupPetRoomScreen(group: g)),
              child: Column(
                children: [
                  Row(
                    children: [
                      Image.asset(g.pet, height: 38),
                      const SizedBox(width: 10),
                      Expanded(child: Text('${g.petName} • ${g.name}', style: b1)),
                      Text('Level ${g.lvl}', style: s1),
                    ],
                  ),
                  Pb(g.xp / 500),
                ],
              ),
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
  }
}