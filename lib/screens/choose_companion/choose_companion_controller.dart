import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../services/group_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_bottom_nav.dart';
import '../create_group/group_created_screen.dart';

class ChooseCompanionController extends ChangeNotifier {
  final GroupDraft? draft;
  late String selectedType = app.petType;
  final TextEditingController nameController = TextEditingController();
  bool busy = false;

  ChooseCompanionController({this.draft});

  void selectType(String type) {
    selectedType = type;
    notifyListeners();
  }

  Future<void> submit(BuildContext context) async {
    if (busy) return;
    final typed = nameController.text.trim();
    final petName = typed.isEmpty
        ? (draft == null ? app.petName : 'Mochi')
        : typed;
    final groupDraft = draft;

    if (groupDraft != null) {
      busy = true;
      notifyListeners();
      try {
        final g = await GroupService.createGroup(
          groupDraft.name,
          groupDraft.desc,
          selectedType,
          petName,
        );
        if (g != null && context.mounted) {
          push(context, GroupCreatedScreen(group: g));
        }
      } catch (_) {
        if (context.mounted) {
          snack(context, 'Could not create the group. Check your connection.');
        }
      } finally {
        busy = false;
        notifyListeners();
      }
    } else {
      app.change(() {
        app.petType = selectedType;
        app.petName = petName;
        app.onboarded = true;
        app.signedIn = true;
      });
      root(context, const QuestieBottomNav());
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }
}