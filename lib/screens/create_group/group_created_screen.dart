import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../group_quests/group_quests_screen.dart';

class GroupCreatedScreen extends StatelessWidget {
  final Group group;
  const GroupCreatedScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const Spacer(),
              const CompanionHeaderCats(height: 110),
              const SizedBox(height: 12),
              Text('Group Created!', style: h1.copyWith(fontSize: 30)),
              Text('Your new group is ready to go. ♡', style: s1),
              const SizedBox(height: 8),
              SelectableText('Share code: ${group.code}', style: b1),
              const Spacer(),
              Btn('Go to Group', () {
                final nav = Navigator.of(context);
                nav.popUntil((r) => r.isFirst);
                nav.push(
                  MaterialPageRoute(
                    builder: (_) => GroupQuestsScreen(group: group),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}