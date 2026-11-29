import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import '../screens/join_group/join_group_screen.dart';
import 'supabase_service.dart';

class DeepLinkService {
  static Future<void> init() async {
    final appLinks = AppLinks();
    appLinks.uriLinkStream.listen(
          (Uri uri) {
        if (uri.host == 'join' || uri.pathSegments.contains('join')) {
          final code = uri.queryParameters['code'];
          if (code != null && code.isNotEmpty) {
            navKey.currentState?.push(
              MaterialPageRoute(builder: (_) => JoinGroupScreen(initialCode: code)),
            );
          }
        }
      },
      onError: (e) => debugPrint('Deep link stream error: $e'),
    );
  }
}