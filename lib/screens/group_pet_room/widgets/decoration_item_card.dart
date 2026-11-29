import 'package:flutter/material.dart';
import '../../../models/room_decoration_model.dart';
import '../../../services/supabase_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/companion_header_cats.dart';

class DecorationItemCard extends StatelessWidget {
  final RoomDecoration item;
  final VoidCallback onUnlock;

  const DecorationItemCard({
    super.key,
    required this.item,
    required this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    final own = app.owned.contains(item.name);
    final lockedReq = item.cost < 0 && app.questsDone < 3;
    final subtitle = own
        ? 'Placed in room'
        : item.cost > 0
        ? '${item.cost} coins'
        : item.cost == 0
        ? 'Free'
        : 'Finish 3 group quests (${app.questsDone} of 3)';

    return Card2(
      child: Row(
        children: [
          IconBox(Text(item.emoji, style: const TextStyle(fontSize: 22))),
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
            const Chip(
              label: Text(
                'Unlocked',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2D7A4A),
                ),
              ),
              backgroundColor: Color(0xFFDFF3E6),
              side: BorderSide.none,
              padding: EdgeInsets.zero,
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