import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import '../add_subject/add_subject_screen.dart';
import 'add_task_controller.dart';
import 'widgets/priority_selector.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? edit;
  const AddTaskScreen({super.key, this.edit});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  late final controller = AddTaskController(editTask: widget.edit);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (_, _) => page(
        context,
        widget.edit == null ? 'Add Task' : 'Edit Task',
        [
          lbl('Task title *'),
          TextField(
            controller: controller.titleController,
            decoration: dec('e.g. Study for finals'),
          ),
          Row(
            children: [
              Expanded(child: lbl('Subject *')),
              GestureDetector(
                onTap: () => push(context, const AddSubjectScreen()),
                child: Text('Add Subject +', style: s1),
              ),
            ],
          ),
          DropdownButtonFormField<int>(
            initialValue: app.subjects.any((s) => s.id == controller.subjectId)
                ? controller.subjectId
                : (app.subjects.isNotEmpty ? app.subjects.first.id : null),
            decoration: dec(''),
            items: [
              for (final s in app.subjects)
                DropdownMenuItem(
                  value: s.id,
                  child: Text(s.code.isNotEmpty ? s.code : s.name),
                ),
            ],
            onChanged: (v) {
              if (v != null) controller.setSubject(v);
            },
          ),
          lbl('Due date'),
          dateTile(context, controller.dueDate, controller.setDueDate),
          lbl('Priority'),
          PrioritySelector(
            value: controller.priority,
            onChanged: controller.setPriority,
          ),
          lbl('Notes (optional)'),
          TextField(
            controller: controller.noteController,
            maxLines: 4,
            decoration: dec('Add details or reminders...'),
          ),
        ],
        bottom: Btn('Save Task', () => controller.save(context)),
      ),
    );
  }
}