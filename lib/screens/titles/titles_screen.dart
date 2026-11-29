import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/xp_progress_bar.dart';
import 'titles_controller.dart';
import 'widgets/title_achievement_card.dart';

class TitlesScreen extends StatefulWidget {
  const TitlesScreen({super.key});

  @override
  State<TitlesScreen> createState() => _TitlesScreenState();
}

class _TitlesScreenState extends State<TitlesScreen> {
  final controller = TitlesController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (_, _) => page(context, 'Titles', [
        Text('Earned for your own effort, shown beside your name.', style: s1),
        const SizedBox(height: 10),
        Seg(
          const ['All', 'Unlocked', 'Locked'],
          controller.selectedTab,
          controller.setTab,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: soft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Text('Showing:  ', style: s1),
              Text(controller.bannerLabel, style: b1),
            ],
          ),
        ),
        for (final item in controller.filteredTitles)
          TitleAchievementCard(item: item),
      ]),
    );
  }
}