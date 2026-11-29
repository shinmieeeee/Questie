import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/companion_header_cats.dart';
import '../../widgets/questie_primary_button.dart';
import '../../widgets/questie_text_field.dart';
import 'settings_controller.dart';
import 'widgets/appearance_selector_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final controller = SettingsController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void info(String t, String m, {List<Widget> extra = const []}) => showDialog(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(t),
      content: Text(m),
      actions: [
        ...extra,
        TextButton(onPressed: () => Navigator.pop(d), child: const Text('OK')),
      ],
    ),
  );

  Widget row(IconData i, String t, String s, VoidCallback f) => Card2(
    onTap: f,
    child: Row(
      children: [
        Icon(i, color: pr),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t, style: b1),
              if (s.isNotEmpty) Text(s, style: s1),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: sub),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return page(
      context,
      'Settings',
      [
        Text('Make Questie yours ♡', style: s1),
        lbl('Display name'),
        TextField(
          controller: controller.nameController,
          onChanged: controller.updateName,
          decoration: dec('Name', prefix: const Icon(Icons.person_outline, color: pr)),
        ),
        lbl('Appearance'),
        AppearanceSelectorTile(
          mode: app.mode,
          onChanged: controller.updateThemeMode,
        ),
        row(
          Icons.settings_outlined,
          'Manage account',
          'Signed in as ${app.email}',
              () => info(
            'Manage account',
            app.email,
            extra: [
              TextButton(
                onPressed: () => controller.deleteAccount(context),
                child: const Text('Delete account & data'),
              ),
            ],
          ),
        ),
        row(
          Icons.notifications_none,
          'Notifications',
          'Task reminders, group updates',
              () => info('Notifications', 'Push reminders are not enabled yet.'),
        ),
        row(
          Icons.shield_outlined,
          'Privacy & Security',
          'Your data, your control',
              () => info(
            'Privacy & Security',
            'Your data is stored in your Questie account. Group members only see group info, never your personal tasks.',
          ),
        ),
        row(
          Icons.help_outline,
          'Help & Support',
          'Get help or contact us',
              () => info(
            'Help & Support',
            'Tap a task to edit it, check the circle to complete it and earn XP for your pet.',
          ),
        ),
      ],
      bottom: Btn('Sign out', () => controller.signOut(context)),
    );
  }
}