# Questie + Supabase setup
1. Supabase > SQL Editor > paste `supabase/schema.sql` > Run.
2. Put your Project URL and anon key in `lib/config.dart`.
3. Supabase > Authentication > URL Configuration > add this Redirect URL: `io.supabase.questie://login-callback/`
4. (While testing) Authentication > Sign In / Providers > Email > turn off "Confirm email", or users must confirm by email before signing in.
5. Android: inside the <activity> in android/app/src/main/AndroidManifest.xml add:
   <intent-filter>
     <action android:name="android.intent.action.VIEW" />
     <category android:name="android.intent.category.DEFAULT" />
     <category android:name="android.intent.category.BROWSABLE" />
     <data android:scheme="io.supabase.questie" android:host="login-callback" />
   </intent-filter>
   iOS: in ios/Runner/Info.plist add a CFBundleURLTypes entry with URL scheme `io.supabase.questie`.
6. `flutter create .` (first time only), `flutter pub get`, `flutter run`.
