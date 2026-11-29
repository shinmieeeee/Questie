import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/auth_service.dart';
import '../../widgets/companion_header_cats.dart';

class LoginController extends ChangeNotifier {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool hidePassword = true;
  bool busy = false;

  void toggleVisibility() {
    hidePassword = !hidePassword;
    notifyListeners();
  }

  Future<void> signIn(BuildContext context) async {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      snack(context, 'Enter your email and password');
      return;
    }

    busy = true;
    notifyListeners();
    try {
      await AuthService.signIn(email: email, password: password);
    } on AuthException catch (e) {
      if (context.mounted) snack(context, e.message);
    } catch (_) {
      if (context.mounted) {
        snack(context, 'Something went wrong. Check your connection.');
      }
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signInWithGoogle(BuildContext context) async {
    try {
      await AuthService.signInWithGoogle();
    } catch (e) {
      if (context.mounted) snack(context, 'Google sign-in failed: $e');
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}