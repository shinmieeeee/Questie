import 'package:flutter/material.dart';
import '../../models/subject_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_text_field.dart';
import '../../widgets/xp_progress_bar.dart';
import '../task_details/task_details_screen.dart';
import 'subject_details_controller.dart';
import 'widgets/subject_completion_ring.dart';

class SubjectDetailsScreen extends StatelessWidget {
  final Subject subject;
  const SubjectDetailsScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final controller = SubjectDetailsController(subject);
    final col = palette[subject.color.clamp(0, palette.length - 1)];

    return ListenableBuilder(
      listenable: app,
      builder: (_, _) => page(context, 'Subject Details', [
        Row(
          children: [
            Container(
              width: 60,
              height: 60,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: col,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                subject.code.isNotEmpty
                    ? subject.shortCode
                    : (subject.name.length >= 2
                        ? subject.name.substring(0, 2).toUpperCase()
                        : subject.name.toUpperCase()),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.code.isNotEmpty ? subject.code : subject.name,
                    style: h1.copyWith(fontSize: 17),
                  ),
                  if (subject.code.isNotEmpty) Text(subject.name, style: s1),
                  Pb(controller.progress),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SubjectCompletionRing(
          progress: controller.progress,
          completedCount: controller.completedCount,
          remainingCount: controller.remainingCount,
        ),
        lbl('Upcoming Tasks'),
        for (final t in controller.upcomingTasks)
          Card2(
            onTap: () => push(context, TaskDetailsScreen(task: t)),
            child: Row(
              children: [
                Expanded(child: Text(t.title, style: b1)),
                Text('Due ${rel(t.due)}', style: s1),
              ],
            ),
          ),
      ]),
    );
  }
}