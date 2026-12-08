import 'package:flutter/material.dart';
import '../../../models/room_decoration_model.dart';
import '../../../services/supabase_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';

class DecorationItemCard extends StatelessWidget {
  final RoomDecoration item;
  final int groupLvl;
  final String petType;
  final VoidCallback onUnlock;
  final VoidCallback onEquip;
  final VoidCallback onUnequip;

  const DecorationItemCard({
    super.key,
    required this.item,
    required this.groupLvl,
    required this.petType,
    required this.onUnlock,
    required this.onEquip,
    required this.onUnequip,
  });

  @override
  Widget build(BuildContext context) {
    final own = app.owned.contains(item.name);
    final equipped = app.isEquipped(item.name);
    final lockedLvl = groupLvl < item.minLevel;
    final lockedReq = (item.cost < 0 && app.questsDone < 3) || lockedLvl;
    final subtitle = own
        ? (equipped ? 'Placed in room' : 'In inventory (Unequipped)')
        : lockedLvl
        ? 'Reach level ${item.minLevel} (now level $groupLvl)'
        : item.cost > 0
        ? '${item.cost} coins'
        : item.cost == 0
        ? 'Free'
        : 'Finish 3 group quests (${app.questsDone} of 3)';

    return Card2(
      child: Row(
        children: [
          IconBox(Image.asset(item.imageFor(petType), width: 24, height: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: b1),
                Text(subtitle, style: s1),
              ],
            ),
          ),
          if (own)
            equipped
                ? TextButton(
              style: TextButton.styleFrom(
                backgroundColor: Colors.grey.shade200,
                foregroundColor: Colors.grey.shade800,
              ),
              onPressed: onUnequip,
              child: const Text(
                'Unequip',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            )
                : TextButton(
              style: TextButton.styleFrom(backgroundColor: pr),
              onPressed: onEquip,
              child: const Text(
                'Equip',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            )
          else if (lockedReq)
            const Chip(
              label: Text(
                'Locked',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
              ),
              side: BorderSide.none,
              padding: EdgeInsets.zero,
            )
          else
            TextButton(
              style: TextButton.styleFrom(backgroundColor: pr),
              onPressed: onUnlock,
              child: const Text(
                'Unlock',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}