import 'package:flutter/material.dart';
import '../../../models/group_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';
import '../../../widgets/xp_progress_bar.dart';

class GroupProgressTab extends StatelessWidget {
  final Group group;
  const GroupProgressTab({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final all = group.quests.expand((q) => q.tasks).toList();
    final dn = all.where((t) => t.done).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card2(
          color: soft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(group.name, style: h1.copyWith(fontSize: 17)),
              Text(
                '${group.quests.where((q) => q.complete).length} of ${group.quests.length} quests complete',
                style: s1,
              ),
              Text(
                '$dn of ${all.length} tasks complete • ${all.isEmpty ? 0 : (dn / all.length * 100).round()}%',
                style: s1,
              ),
              Pb(all.isEmpty ? 0 : dn / all.length),
            ],
          ),
        ),
        for (final m in group.members)
          Card2(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name, style: b1),
                Text(
                  '${doneBy(group, m.id)} of ${allBy(group, m.id)} assigned tasks',
                  style: s1,
                ),
                Pb(allBy(group, m.id) == 0
                    ? 0
                    : doneBy(group, m.id) / allBy(group, m.id)),
              ],
            ),
          ),
      ],
    );
  }
}