import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/quest_model.dart';
import '../../services/group_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/companion_header_cats.dart';
import '../level_up/level_up_screen.dart';

class QuestDetailsController {
  final String groupId;
  final String questId;

  QuestDetailsController(this.groupId, this.questId);

  Group? get group => app.group(groupId);
  Quest? get quest {
    final g = group;
    return g == null ? null : app.questOf(g, questId);
  }

  Future<void> toggleQuestTask(
      BuildContext context,
      Group g,
      Quest q,
      QuestTask t,
      ) async {
    final wasRewarded = q.rewarded;
    final levelledUp = await GroupService.toggleQuestTask(g, q, t);
    if (!context.mounted) return;
    if (!wasRewarded && q.rewarded) {
      snack(context, 'Quest complete! +100 group XP, +30 coins');
    }
    if (levelledUp) showLevelUpDialog(context);
  }
}