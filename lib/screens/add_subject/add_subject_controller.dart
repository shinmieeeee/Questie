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
    final name = nameController.text.trim();
    final codeText = codeController.text.trim();
    if (name.isEmpty && codeText.isEmpty) return;
    final code = codeText.isEmpty
        ? (name.length >= 3 ? name.substring(0, 3).toUpperCase() : name.toUpperCase())
        : codeText;
    final subjectName = name.isEmpty ? code : name;

    TaskService.addSubject(
      code,
      subjectName,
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