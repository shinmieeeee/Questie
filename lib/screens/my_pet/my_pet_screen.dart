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

    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        return page(
          context,
          'My Pet',
          [
            Container(
              height: 200,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/petroom_bgimage.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      child: SizedBox(
                        width: 140,
                        height: 140,
                        child: Image.asset(app.currentPetAsset, fit: BoxFit.contain),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Card2(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('${app.petName} ♡', style: h1.copyWith(fontSize: 20)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(
                          color: pr,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'Level ${app.lvl}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${app.xp} / 500 XP • ${500 - app.xp} XP to Level ${app.lvl + 1}',
                    style: s1.copyWith(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Pb(app.xp / 500),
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
            if (app.groups.length > 1)
              Card2(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const IconBox(Icon(Icons.group_outlined, color: pr)),
                        const SizedBox(width: 12),
                        Text('Group Pet Rooms', style: b1),
                        const Spacer(),
                        Text(
                          '${app.groups.length} groups',
                          style: s1.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final g in app.groups) ...[
                      InkWell(
                        onTap: () => controller.openGroupPetRoom(context, g),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(g.name, style: b1),
                                    Text('Level ${g.lvl}', style: s1),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right, color: sub),
                            ],
                          ),
                        ),
                      ),
                      if (g != app.groups.last)
                        Divider(height: 8, color: line),
                    ],
                  ],
                ),
              )
            else
              Card2(
                onTap: () => controller.openGroupPetRoom(
                  context,
                  app.groups.isEmpty ? null : app.groups.first,
                ),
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
      },
    );
  }
}