import 'package:flutter/material.dart';
import '../../services/task_service.dart';

class AddSubjectController extends ChangeNotifier {
  final codeController = TextEditingController();
  final nameController = TextEditingController();
  int selectedColor = 0;

  void selectColor(int index) {
    selectedColor = index;
    notifyListeners();
  }

  void save(BuildContext context) {
    if (codeController.text.trim().isEmpty) return;
    TaskService.addSubject(
      codeController.text.trim(),
      nameController.text.trim(),
      selectedColor,
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    codeController.dispose();
    nameController.dispose();
    super.dispose();
  }
}