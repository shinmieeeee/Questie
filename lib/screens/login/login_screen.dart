import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import '../sign_up/sign_up_screen.dart';
import 'login_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final controller = LoginController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (_, _) => Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 24),
              Text('Welcome back!', style: h1.copyWith(fontSize: 28)),
              Text('Let’s get back on track ♡', style: s1.copyWith(fontSize: 14)),
              const Align(
                alignment: Alignment.centerRight,
                child: CompanionHeaderCats(height: 56),
              ),
              lbl('Email'),
              TextField(
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: dec(
                  'aerilianshin@example.com',
                  prefix: const Icon(Icons.mail_outline, color: pr),
                ),
              ),
              lbl('Password'),
              TextField(
                controller: controller.passwordController,
                obscureText: controller.hidePassword,
                decoration: dec(
                  '••••••••',
                  prefix: const Icon(Icons.lock_outline, color: pr),
                  suffix: IconButton(
                    onPressed: controller.toggleVisibility,
                    icon: Icon(
                      controller.hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: pr,
                    ),
                  ),
                ),
              ),
              Btn(
                controller.busy ? 'Please wait…' : 'Sign in',
                controller.busy ? () {} : () => controller.signIn(context),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Center(child: Text('or', style: s1)),
              ),
              Btn(
                'Continue with Google',
                    () => controller.signInWithGoogle(context),
                outline: true,
              ),
              TextButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const SignUpScreen()),
                ),
                child: Text('Don’t have an account? Sign Up', style: b1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}