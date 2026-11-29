import 'package:flutter/material.dart';
import '../../../models/group_model.dart';
import '../../../services/supabase_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';

class GroupMembersTab extends StatelessWidget {
  final Group group;
  const GroupMembersTab({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card2(
          child: Row(
            children: [
              const Icon(Icons.vpn_key_outlined, color: pr),
              const SizedBox(width: 12),
              Expanded(child: Text('Group code', style: b1)),
              SelectableText(group.code, style: h1.copyWith(fontSize: 18)),
            ],
          ),
        ),
        Text(
          'Share this code so friends can join from their own phone.',
          style: s1,
        ),
        const SizedBox(height: 10),
        for (final m in group.members)
          Card2(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.id == app.uid ? '${m.name} (you)' : m.name, style: b1),
                Text(
                  '${m.role == 'leader' ? 'Leader' : 'Member'} • ${doneBy(group, m.id)} tasks completed',
                  style: s1,
                ),
              ],
            ),
          ),
      ],
    );
  }
}