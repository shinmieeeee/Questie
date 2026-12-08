class UserProfile {
  String uid;
  String displayName;
  String email;
  bool onboarded;
  int coins;
  int early;
  int helped;
  int themeMode;
  List<String> owned;
  List<String> equipped;

  UserProfile({
    this.uid = '',
    this.displayName = '',
    this.email = '',
    this.onboarded = false,
    this.coins = 0,
    this.early = 0,
    this.helped = 0,
    this.themeMode = 1,
    List<String>? owned,
    List<String>? equipped,
  })  : owned = owned ?? ['Cozy Rug'],
        equipped = equipped ?? ['Cozy Rug'];
}