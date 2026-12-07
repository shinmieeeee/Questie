import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import '../login/login_screen.dart';
import 'sign_up_controller.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final controller = SignUpController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget eye() => IconButton(
      onPressed: controller.toggleVisibility,
      icon: Icon(
        controller.hidePassword
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
        color: pr,
      ),
    );

    return ListenableBuilder(
      listenable: controller,
      builder: (_, _) => Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 24),
              Text('Sign Up', style: h1.copyWith(fontSize: 28)),
              Text('Start growing with Questie ♡', style: s1.copyWith(fontSize: 14)),
              const Align(
                alignment: Alignment.centerRight,
                child: CompanionHeaderCats(height: 56),
              ),
              lbl('Display name'),
              TextField(
                controller: controller.nameController,
                decoration: dec(
                  'AeriLianShin'
                  ,prefix: const Icon(Icons.person_outline, color: pr),
                ),
              ),
              lbl('Email'),
              TextField(
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: dec(
                  'Enter your email',
                  prefix: const Icon(Icons.mail_outline, color: pr),
                ),
              ),
              lbl('Password'),
              TextField(
                controller: controller.passwordController,
                obscureText: controller.hidePassword,
                decoration: dec(
                  'At least 8 characters',
                  prefix: const Icon(Icons.lock_outline, color: pr),
                  suffix: eye(),
                ),
              ),
              lbl('Confirm password'),
              TextField(
                controller: controller.confirmController,
                obscureText: controller.hidePassword,
                decoration: dec(
                  'Confirm password',
                  prefix: const Icon(Icons.lock_outline, color: pr),
                  suffix: eye(),
                ),
              ),
              Btn(
                controller.busy ? 'Please wait…' : 'Create account',
                controller.busy ? () {} : () => controller.signUp(context),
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
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                child: Text('Already have an account? Sign in', style: b1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}