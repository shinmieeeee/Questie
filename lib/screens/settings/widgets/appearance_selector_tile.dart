import 'package:flutter/material.dart';
import '../../../widgets/xp_progress_bar.dart';

class AppearanceSelectorTile extends StatelessWidget {
  final int mode;
  final ValueChanged<int> onChanged;

  const AppearanceSelectorTile({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Seg(const ['Light', 'System', 'Dark'], mode, onChanged);
  }
}