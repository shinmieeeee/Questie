import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import 'choose_companion_controller.dart';
import 'widgets/companion_selection_card.dart';

class ChooseCompanionScreen extends StatefulWidget {
  final GroupDraft? draft;
  const ChooseCompanionScreen({super.key, this.draft});

  @override
  State<ChooseCompanionScreen> createState() => _ChooseCompanionScreenState();
}

class _ChooseCompanionScreenState extends State<ChooseCompanionScreen> {
  late final controller = ChooseCompanionController(draft: widget.draft);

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
        'Choose your companion',
        [
          Text('Pick a buddy to grow with you.', style: s1),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final t in const ['dog', 'cat'])
                CompanionSelectionCard(
                  type: t,
                  selected: controller.selectedType == t,
                  onTap: () => controller.selectType(t),
                ),
            ],
          ),
          lbl('Give your pet a name:'),
          TextField(controller: controller.nameController, decoration: dec('Mochi')),
          const SizedBox(height: 14),
          Card2(
            color: soft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('☆  Earn XP when you finish tasks', style: s1),
                const SizedBox(height: 6),
                Text('♡  Grow together at your own pace', style: s1),
              ],
            ),
          ),
        ],
        bottom: Btn('Continue', () => controller.submit(context)),
      ),
    );
  }
}