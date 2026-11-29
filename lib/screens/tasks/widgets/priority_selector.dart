import 'package:flutter/material.dart';
import '../../../widgets/xp_progress_bar.dart';

class PrioritySelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const PrioritySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Seg(const ['Low', 'Medium', 'High'], value, onChanged);
  }
}