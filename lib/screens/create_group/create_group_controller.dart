import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/group_model.dart';
import '../../widgets/companion_header_cats.dart';
import '../choose_companion/choose_companion_screen.dart';

class CreateGroupController extends ChangeNotifier {
  final nameController = TextEditingController();
  final descController = TextEditingController();
  XFile? selectedImage;

  Future<void> pickIcon(BuildContext context) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      selectedImage = picked;
      notifyListeners();
    }
  }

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
          iconPath: selectedImage?.path,
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    descController.dispose();
    super.dispose();
  }
}