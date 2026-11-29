import 'package:flutter/material.dart';
import '../../../widgets/xp_progress_bar.dart';

class TaskFilterTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const TaskFilterTabs({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Seg(const ['All', 'To do', 'Done'], selectedIndex, onChanged);
  }
}