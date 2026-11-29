import 'package:flutter/material.dart';
import '../../../models/group_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';

class StudyTeamCard extends StatelessWidget {
  final Group group;
  final VoidCallback onTap;

  const StudyTeamCard({
    super.key,
    required this.group,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final initials =
    group.name.substring(0, group.name.length > 1 ? 2 : 1).toUpperCase();
    return Card2(
      onTap: onTap,
      child: Row(
        children: [
          IconBox(Text(initials, style: b1)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(group.name, style: b1),
                Text(
                  '${group.members.length} members • ${group.active.length} active quest${group.active.length == 1 ? '' : 's'}',
                  style: s1,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: sub),
        ],
      ),
    );
  }
}