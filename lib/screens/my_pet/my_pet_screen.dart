import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/xp_progress_bar.dart';
import 'my_pet_controller.dart';

class MyPetScreen extends StatelessWidget {
  const MyPetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MyPetController();

    return page(
      context,
      'My Pet',
      [
        Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [soft, soft2],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Image.asset(app.petModel.happyAsset, height: 170),
              Text('${app.petName} ♡', style: h1.copyWith(fontSize: 26)),
              Text('Level ${app.lvl}', style: b1.copyWith(fontSize: 16)),
              Pb(app.xp / 500),
              const SizedBox(height: 8),
              Text(
                '${app.xp} / 500 XP • ${500 - app.xp} XP to Level ${app.lvl + 1}',
                style: s1.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        Card2(
          onTap: () => controller.openTitles(context),
          child: Row(
            children: [
              const IconBox(Icon(Icons.star_outline, color: pr)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Titles', style: b1),
                    Text(
                      app.early >= 3 ? 'The Early Bird' : 'No title yet',
                      style: s1,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: sub),
            ],
          ),
        ),
        Card2(
          onTap: () => controller.openGroupPetRoom(context),
          child: Row(
            children: [
              const IconBox(Icon(Icons.group_outlined, color: pr)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Group Pet Room', style: b1),
                    Text(
                      app.groups.isEmpty
                          ? 'Join a group first'
                          : '${app.groups.first.name} • Level ${app.groups.first.lvl}',
                      style: s1,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: sub),
            ],
          ),
        ),
      ],
      automaticBack: false,
    );
  }
}