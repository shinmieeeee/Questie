import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/questie_primary_button.dart';
import 'welcome_controller.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = WelcomeController();
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const Spacer(),
              Image.asset('assets/icons/logo_questie.png', width: 170),
              const SizedBox(height: 8),
              Text(
                'plan • focus • achieve',
                style: TextStyle(color: sub, fontSize: 15),
              ),
              const Spacer(),
              Btn('Get Started', () => controller.goToSignUp(context)),
              TextButton(
                onPressed: () => controller.goToLogin(context),
                child: Text('Sign in', style: b1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}