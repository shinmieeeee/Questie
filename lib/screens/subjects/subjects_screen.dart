import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../add_subject/add_subject_screen.dart';
import '../subject_details/subject_details_screen.dart';
import 'subjects_controller.dart';
import 'widgets/subject_progress_card.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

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
            SubjectProgressCard(
              subject: s,
              onTap: () => push(context, SubjectDetailsScreen(subject: s)),
            ),
        ],
        bottom: Btn('+ Add subject', () => push(context, const AddSubjectScreen())),
      ),
    );
  }
}