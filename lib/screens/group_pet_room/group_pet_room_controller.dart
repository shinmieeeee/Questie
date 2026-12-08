import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/room_decoration_model.dart';
import '../../services/pet_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/companion_header_cats.dart';

class GroupPetRoomController {
  final String groupId;
  GroupPetRoomController(this.groupId);

  Group? get group => app.group(groupId);

  void unlock(BuildContext context, RoomDecoration item) {
    final lvl = group?.lvl ?? 1;
    if (lvl < item.minLevel) {
      snack(context, 'Reach group level ${item.minLevel} to unlock this');
      return;
    }
    final cost = item.cost < 0 ? 0 : item.cost;
    if (app.coins < cost) {
      snack(context, 'Not enough coins yet – finish tasks to earn more');
      return;
    }
    PetService.unlockDecoration(item.name, cost);
  }

  void equip(String name) {
    PetService.equipDecoration(name);
  }

  void unequip(String name) {
    PetService.unequipDecoration(name);
  }
}