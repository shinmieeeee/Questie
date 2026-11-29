import 'package:flutter/material.dart';
import '../../main.dart';
import '../../services/auth_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/companion_header_cats.dart';
import '../welcome/welcome_screen.dart';

class SettingsController {
  final nameController = TextEditingController(text: app.user);

  void updateName(String val) {
    if (val.trim().isNotEmpty) {
      app.change(() => app.user = val.trim());
    }
  }

  void updateThemeMode(int mode) {
    app.change(() => app.mode = mode);
    WidgetsBinding.instance.addPostFrameCallback((_) => rebuildAll());
  }

  Future<void> signOut(BuildContext context) async {
    await AuthService.signOut();
    if (context.mounted) root(context, const WelcomeScreen());
  }

  Future<void> deleteAccount(BuildContext context) async {
    try {
      await AuthService.deleteAccount();
      if (context.mounted) root(context, const WelcomeScreen());
    } catch (_) {
      if (context.mounted) snack(context, 'Could not delete the account');
    }
  }

  void dispose() => nameController.dispose();
}