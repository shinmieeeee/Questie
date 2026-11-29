import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class AuthService {
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String displayName,
  }) =>
      sb.auth.signUp(
        email: email,
        password: password,
        data: {'name': displayName},
        emailRedirectTo:
        kIsWeb ? Uri.base.origin : 'io.supabase.questie://login-callback',
      );

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) =>
      sb.auth.signInWithPassword(email: email, password: password);

  static Future<void> signInWithGoogle() => sb.auth.signInWithOAuth(
    OAuthProvider.google,
    redirectTo:
    kIsWeb ? Uri.base.origin : 'io.supabase.questie://login-callback',
  );

  static Future<void> signOut() async {
    await sb.auth.signOut();
    app.reset();
  }

  static Future<void> deleteAccount() async {
    await sb.rpc('delete_my_account');
    await sb.auth.signOut();
    app.reset();
  }
}