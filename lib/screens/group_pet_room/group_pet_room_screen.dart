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
              child: LayoutBuilder(
                builder: (context, box) {
                  final roomW = box.maxWidth;
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          app.isEquipped('Luxury Room')
                              ? 'assets/icons/room_lvl10.jpg'
                              : 'assets/images/petroom_bgimage.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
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
                      // Pet Bed (unlocks at level 6): centered on the rug, pet sits in it
                      if (app.isEquipped('Pet Bed'))
                        Positioned(
                          bottom: -14,
                          child: Image.asset(
                            'assets/icons/bed_lvl6-7.png',
                            width: 140,
                            height: 140,
                            fit: BoxFit.contain,
                          ),
                        ),
                      if (app.isEquipped('Study Lamp'))
                        Positioned(
                          left: 30,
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
                      // Feeding Station (unlocks at level 8): right of the pet
                      if (app.isEquipped('Feeding Station'))
                        Positioned(
                          left: roomW / 2 + 60,
                          bottom: 6,
                          child: Image.asset(
                            'assets/icons/feedingstation_lvl8-9.png',
                            width: 90,
                            height: 90,
                            fit: BoxFit.contain,
                          ),
                        ),
                      // Pet Toy (unlocks at level 4): small, in front of the pet
                      if (app.isEquipped('Pet Toy'))
                        Positioned(
                          bottom: 0,
                          child: Image.asset(
                            g.petType == 'dog'
                                ? 'assets/icons/dog_lvl4-5.png'
                                : 'assets/icons/cat_lvl4-5.png',
                            width: 50,
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card2(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text('${g.petName} • Level ${g.lvl}', style: b1)),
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
              groupLvl: g.lvl,
              petType: g.petType,
              onUnlock: () => controller.unlock(context, item),
              onEquip: () => controller.equip(item.name),
              onUnequip: () => controller.unequip(item.name),
            ),
        ]);
      },
    );
  }
}