import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import 'join_group_controller.dart';

class JoinGroupScreen extends StatefulWidget {
  final String? initialCode;
  const JoinGroupScreen({super.key, this.initialCode});

  @override
  State<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends State<JoinGroupScreen> {
  late final controller = JoinGroupController(initialCode: widget.initialCode);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return page(
      context,
      'Join Group',
      [
        Text('Grow as one ♡', style: s1),
        const SizedBox(height: 10),
        const Center(child: CompanionHeaderCats(height: 90)),
        Card2(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              lbl('Group code *'),
              TextField(
                controller: controller.codeController,
                maxLength: 6,
                textCapitalization: TextCapitalization.characters,
                decoration: dec('Enter 6-character code'),
              ),
              Text('ⓘ Ask your group leader for the code.', style: s1),
            ],
          ),
        ),
      ],
      bottom: Btn('Join group', () => controller.join(context)),
    );
  }
}