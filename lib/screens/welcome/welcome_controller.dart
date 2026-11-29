import 'package:flutter/material.dart';
import '../../widgets/companion_header_cats.dart';
import '../login/login_screen.dart';
import '../sign_up/sign_up_screen.dart';

class WelcomeController {
  void goToSignUp(BuildContext context) =>
      push(context, const SignUpScreen());

  void goToLogin(BuildContext context) =>
      push(context, const LoginScreen());
}