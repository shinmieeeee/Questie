import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../widgets/companion_header_cats.dart';
import '../choose_companion/choose_companion_screen.dart';

class CreateGroupController {
  final nameController = TextEditingController();
  final descController = TextEditingController();

  void next(BuildContext context) {
    if (nameController.text.trim().isEmpty) {
      snack(context, 'Please enter a group name');
      return;
    }
    push(
      context,
      ChooseCompanionScreen(
        draft: GroupDraft(
          nameController.text.trim(),
          descController.text.trim(),
        ),
      ),
    );
  }

  void dispose() {
    nameController.dispose();
    descController.dispose();
  }
}