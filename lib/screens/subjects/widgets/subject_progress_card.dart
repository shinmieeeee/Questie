import 'package:flutter/material.dart';
import '../../../models/subject_model.dart';
import '../../../services/supabase_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';
import '../../../widgets/xp_progress_bar.dart';

class SubjectProgressCard extends StatelessWidget {
  final Subject subject;
  final VoidCallback onTap;

  const SubjectProgressCard({
    super.key,
    required this.subject,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tasks = app.tasks.where((t) => t.subject == subject.id).toList();
    final col = palette[subject.color.clamp(0, palette.length - 1)];
    final avatarText = subject.code.isNotEmpty
        ? subject.shortCode
        : (subject.name.length >= 2
            ? subject.name.substring(0, 2).toUpperCase()
            : subject.name.toUpperCase());
    final displayName = subject.code.isNotEmpty ? subject.code : subject.name;

    return Card2(
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: col.withValues(alpha: 0.35),
            child: Text(avatarText, style: b1),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(displayName, style: b1),
                Text(
                  '${tasks.where((t) => t.done).length} of ${tasks.length} tasks done',
                  style: s1,
                ),
                Pb(app.progress(tasks)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: sub),
        ],
      ),
    );
  }
}