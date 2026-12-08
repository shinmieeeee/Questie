import 'package:flutter/material.dart';
import '../../models/subject_model.dart';
import '../../services/supabase_service.dart';
import '../../services/task_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../add_subject/add_subject_screen.dart';
import '../subject_details/subject_details_screen.dart';
import 'subjects_controller.dart';
import 'widgets/subject_progress_card.dart';

const Color _danger = Color(0xFFD64545);

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  /// Red panel revealed while the card is slid to the left.
  Widget _deleteBackground() => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.only(right: 22),
    alignment: Alignment.centerRight,
    decoration: BoxDecoration(
      color: _danger,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.delete_outline, color: Colors.white),
        SizedBox(width: 6),
        Text(
          'Delete',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );

  Future<bool> _confirmDelete(BuildContext context, Subject subject) async {
    if (app.subjects.length <= 1) {
      snack(context, 'You need to keep at least one subject.');
      return false;
    }
    final taskCount = app.tasks.where((t) => t.subject == subject.id).length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: card,
        title: Text('Delete ${subject.code.isNotEmpty ? subject.code : subject.name}?', style: h1),
        content: Text(
          taskCount == 0
              ? 'This subject will be removed.'
              : 'This subject and its $taskCount '
              '${taskCount == 1 ? 'task' : 'tasks'} will be removed. '
              'This can’t be undone.',
          style: s1.copyWith(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: b1),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: _danger, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final controller = SubjectsController();
    return ListenableBuilder(
      listenable: app,
      builder: (_, _) => page(
        context,
        'Subjects',
        [
          for (final s in controller.subjects)
            Dismissible(
              key: ValueKey('subject-${s.id}'),
              direction: DismissDirection.endToStart,
              dismissThresholds: const {DismissDirection.endToStart: 0.35},
              background: _deleteBackground(),
              confirmDismiss: (_) => _confirmDelete(context, s),
              onDismissed: (_) => TaskService.deleteSubject(s),
              child: SubjectProgressCard(
                subject: s,
                onTap: () => push(context, SubjectDetailsScreen(subject: s)),
              ),
            ),
        ],
        bottom: Btn('+ Add subject', () => push(context, const AddSubjectScreen())),
      ),
    );
  }
}