import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../services/supabase_service.dart';
import '../../widgets/companion_header_cats.dart';
import '../group_pet_room/group_pet_room_screen.dart';
import '../titles/titles_screen.dart';

class MyPetController {
  void openTitles(BuildContext context) =>
      push(context, const TitlesScreen());

  void openGroupPetRoom(BuildContext context, [Group? group]) {
    if (app.groups.isEmpty) {
      snack(context, 'Join or create a group first');
      return;
    }
    final targetGroup = group ?? app.groups.first;
    push(context, GroupPetRoomScreen(group: targetGroup));
  }
}