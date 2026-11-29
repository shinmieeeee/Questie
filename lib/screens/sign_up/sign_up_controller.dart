import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/auth_service.dart';
import '../../widgets/companion_header_cats.dart';

class SignUpController extends ChangeNotifier {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool hidePassword = true;
  bool busy = false;

  void toggleVisibility() {
    hidePassword = !hidePassword;
    notifyListeners();
  }

  Future<void> signUp(BuildContext context) async {
    final name = nameController.text.trim();
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    if (name.isEmpty) {
      snack(context, 'Please enter a display name');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      snack(context, 'Enter a valid email');
      return;
    }
    if (password.length < 8) {
      snack(context, 'Password needs at least 8 characters');
      return;
    }
    if (password != confirmController.text) {
      snack(context, 'Passwords do not match');
      return;
    }

    busy = true;
    notifyListeners();
    try {
      final res = await AuthService.signUp(
        email: email,
        password: password,
        displayName: name,
      );
      if (res.session == null && context.mounted) {
        snack(
          context,
          'Check your email to confirm your account, then sign in.',
        );
      }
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
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }
}