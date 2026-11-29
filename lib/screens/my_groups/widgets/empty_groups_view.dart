import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';

class EmptyGroupsView extends StatelessWidget {
  const EmptyGroupsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        const Center(child: CompanionHeaderCats(height: 90)),
        const SizedBox(height: 12),
        Center(
          child: Text('You’re not in any groups yet!', style: h1.copyWith(fontSize: 18)),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            'Join a group or create one to accomplish tasks together.',
            style: s1,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}