import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import 'add_subject_controller.dart';

class AddSubjectScreen extends StatefulWidget {
  const AddSubjectScreen({super.key});

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {
  final controller = AddSubjectController();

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
        'Add Subject',
        [
          Center(
            child: Text(
              'Add a subject to keep track of your academic progress! ♡',
              style: s1,
              textAlign: TextAlign.center,
            ),
          ),
          lbl('Subject code *'),
          TextField(
            controller: controller.codeController,
            decoration: dec('e.g. CS 211'),
          ),
          lbl('Subject name *'),
          TextField(
            controller: controller.nameController,
            decoration: dec('e.g. Object-Oriented Programming'),
          ),
          lbl('Color'),
          Row(
            children: [
              for (var k = 0; k < palette.length; k++)
                GestureDetector(
                  onTap: () => controller.selectColor(k),
                  child: Container(
                    width: 30,
                    height: 30,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: palette[k],
                      shape: BoxShape.circle,
                    ),
                    child: controller.selectedColor == k
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          const Center(child: CompanionHeaderCats(height: 80)),
        ],
        bottom: Btn('Save Subject', () => controller.save(context)),
      ),
    );
  }
}