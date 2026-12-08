import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import 'level_up_controller.dart';

void showLevelUpDialog(BuildContext context) => showDialog(
  context: context,
  builder: (dialogCtx) => LevelUpScreen(
    onContinue: () => Navigator.pop(dialogCtx),
  ),
);

class LevelUpScreen extends StatelessWidget {
  final VoidCallback onContinue;
  const LevelUpScreen({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final controller = LevelUpController();

    return Dialog(
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 130,
              height: 130,
              child: Image.asset(controller.petHappyAsset, fit: BoxFit.contain),
            ),
            const SizedBox(height: 8),
            Text(
              'Level Up!',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: ink),
            ),
            Text(
              '${controller.petName} reached Level ${controller.level}! ♡',
              style: s1,
            ),
            const SizedBox(height: 14),
            Card2(
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: pr,
                    child: Icon(Icons.arrow_upward, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Level ${controller.level}', style: b1),
                      Text('New milestone unlocked', style: s1),
                    ],
                  ),
                ],
              ),
            ),
            Card2(
              color: soft,
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline, color: pr),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("What's next?", style: b1),
                        Text(
                          'Keep completing tasks and caring for your pet!',
                          style: s1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Btn('Continue', onContinue),
          ],
        ),
      ),
    );
  }
}