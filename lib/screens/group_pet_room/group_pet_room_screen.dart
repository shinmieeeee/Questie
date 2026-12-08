import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/room_decoration_model.dart';
import '../../services/supabase_service.dart';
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
                    left: 12,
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
                  if (app.isEquipped('Bookshelf'))
                    Positioned(
                      right: 4,
                      bottom: 0,
                      child: Image.asset(
                        'assets/icons/bookshelf.png',
                        width: 190,
                        height: 230,
                        fit: BoxFit.contain,
                      ),
                    ),
                  if (app.isEquipped('Cozy Rug'))
                    Positioned(
                      bottom: 12,
                      child: Image.asset(
                        'assets/icons/rug.png',
                        width: 150,
                        height: 75,
                        fit: BoxFit.contain,
                      ),
                    ),
                  if (app.isEquipped('Study Lamp'))
                    Positioned(
                      left: 48,
                      bottom: 14,
                      child: Image.asset(
                        'assets/icons/lamp.png',
                        width: 95,
                        height: 115,
                        fit: BoxFit.contain,
                      ),
                    ),
                  Positioned(
                    bottom: 22,
                    child: SizedBox(
                      width: 130,
                      height: 130,
                      child: Image.asset(g.pet, fit: BoxFit.contain),
                    ),
                  ),
                ],
              ),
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
              onEquip: () => controller.equip(item.name),
              onUnequip: () => controller.unequip(item.name),
            ),
        ]);
      },
    );
  }
}