import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/group_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/companion_header_cats.dart';
import '../group_quests/group_quests_screen.dart';

class JoinGroupController {
  final TextEditingController codeController;

  JoinGroupController({String? initialCode})
      : codeController = TextEditingController(text: initialCode ?? '');

  Future<void> join(BuildContext context) async {
    final k = codeController.text.trim().toUpperCase();
    if (k.length != 6) {
      snack(context, 'Codes are 6 characters');
      return;
    }
    if (app.groups.any((g) => g.code == k)) {
      snack(context, 'You’re already in that group');
      return;
    }

    try {
      final g = await GroupService.joinGroup(k);
      if (g == null || !context.mounted) return;
      final nav = Navigator.of(context);
      nav.popUntil((r) => r.isFirst);
      nav.push(
        MaterialPageRoute(builder: (_) => GroupQuestsScreen(group: g)),
      );
    } on PostgrestException catch (e) {
      if (context.mounted) {
        snack(
          context,
          e.message.contains('not found') ? 'No group with that code' : e.message,
        );
      }
    } catch (_) {
      if (context.mounted) {
        snack(context, 'Something went wrong. Check your connection.');
      }
    }
  }

  void dispose() => codeController.dispose();
}