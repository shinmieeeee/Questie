import 'dart:io';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import 'create_group_controller.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final controller = CreateGroupController();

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
        'Create Group',
        [
          Center(child: Text('Get things done, together ♡', style: s1)),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => controller.pickIcon(context),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Card2(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Column(
                        children: [
                          if (controller.selectedImage != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(controller.selectedImage!.path),
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            )
                          else
                            const IconBox(Icon(Icons.group_add_outlined, color: pr)),
                          const SizedBox(height: 6),
                          Text(
                            controller.selectedImage != null ? 'Change Group Icon' : 'Add Group Icon',
                            style: b1.copyWith(color: pr),
                          ),
                          Text('(JPG, PNG)', style: s1),
                        ],
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  right: 12,
                  top: -22,
                  child: CompanionHeaderCats(height: 42),
                ),
              ],
            ),
          ),
          lbl('Group name *'),
          TextField(
            controller: controller.nameController,
            decoration: dec('Thesis Team'),
          ),
          lbl('Description'),
          TextField(
            controller: controller.descController,
            maxLines: 4,
            decoration: dec('Tell us more about your group...'),
          ),
        ],
        bottom: Btn('Create group', () => controller.next(context)),
      ),
    );
  }
}