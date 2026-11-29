import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/room_decoration_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_text_field.dart';
import '../../widgets/xp_progress_bar.dart';
import 'group_pet_room_controller.dart';
import 'widgets/decoration_item_card.dart';

class GroupPetRoomScreen extends StatelessWidget {
  final Group group;
  const GroupPetRoomScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final controller = GroupPetRoomController(group.id);

    return ListenableBuilder(
      listenable: app,
      builder: (_, _) {
        final g = controller.group;
        if (g == null) return gone(context);

        return page(context, 'Group Pet Room', [
          Container(
            height: 190,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [soft, soft2]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  right: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0C4),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '🪙 ${app.coins} coins',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF8A6A10),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 26,
                  child: Container(
                    width: 190,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFA8D3A0),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 34,
                  child: Image.asset(g.pet, height: 120),
                ),
                Positioned(
                  left: 14,
                  bottom: 14,
                  child: Text(
                    [
                      for (final d in RoomDecoration.catalog)
                        if (app.owned.contains(d.name)) d.emoji
                    ].join(' '),
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card2(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text('${g.petName} • Level ${g.lvl}', style: b1)),
                    Text('${g.xp} / 500 group XP', style: s1),
                  ],
                ),
                Pb(g.xp / 500),
              ],
            ),
          ),
          lbl('Decorations ♡'),
          for (final item in RoomDecoration.catalog)
            DecorationItemCard(
              item: item,
              onUnlock: () => controller.unlock(context, item),
            ),
        ]);
      },
    );
  }
}