import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'screens/choose_companion/choose_companion_screen.dart';
import 'screens/welcome/welcome_screen.dart';
import 'services/deep_link_service.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';
import 'widgets/questie_bottom_nav.dart';

bool _entering = false;

Future<void> _enter() async {
  if (_entering || app.signedIn || sb.auth.currentSession == null) return;
  _entering = true;
  try {
    await app.loadAll().timeout(const Duration(seconds: 15));
  } catch (e, st) {
    debugPrint('loadAll failed: $e\n$st');
    _entering = false;
    return;
  }
  _entering = false;
  navKey.currentState?.pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (_) =>
      app.onboarded ? const QuestieBottomNav() : const ChooseCompanionScreen(),
    ),
        (_) => false,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Supabase.initialize(
      url: kSupabaseUrl,
      publishableKey: kSupabaseAnonKey,
    );
  } catch (e, st) {
    debugPrint('Supabase init failed: $e\n$st');
  }

  await app.loadLocalPrefs();
  runApp(const QuestieApp());
  await DeepLinkService.init();

  sb.auth.onAuthStateChange.listen(
        (d) {
      if (d.event == AuthChangeEvent.signedIn ||
          d.event == AuthChangeEvent.initialSession) {
        _enter();
      }
    },
    onError: (e) => debugPrint('AUTH ERROR: $e'),
  );
  _enter();
}

void rebuildAll() {
  void v(Element e) {
    e.markNeedsBuild();
    e.visitChildren(v);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(v);
}

class QuestieApp extends StatefulWidget {
  const QuestieApp({super.key});

  @override
  State<QuestieApp> createState() => _QuestieAppState();
}

class _QuestieAppState extends State<QuestieApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // When the theme is "System", follow the phone switching light <-> dark.
  @override
  void didChangePlatformBrightness() {
    if (app.mode == 1) {
      app.refreshTheme();
      WidgetsBinding.instance.addPostFrameCallback((_) => rebuildAll());
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (_, _) {
      final b = app.dark ? Brightness.dark : Brightness.light;
      return MaterialApp(
        title: 'Questie',
        debugShowCheckedModeBanner: false,
        navigatorKey: navKey,
        theme: AppTheme.build(b),
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: app.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: child!,
        ),
        home: app.signedIn
            ? (app.onboarded
            ? const QuestieBottomNav()
            : const ChooseCompanionScreen())
            : const WelcomeScreen(),
      );
    },
  );
}