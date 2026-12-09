import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/group_model.dart';
import '../models/pet_model.dart';
import '../models/quest_model.dart';
import '../models/subject_model.dart';
import '../models/task_model.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import 'group_service.dart';

SupabaseClient get sb => Supabase.instance.client;
final navKey = GlobalKey<NavigatorState>();

class AppState extends ChangeNotifier {
  final UserProfile profile = UserProfile();
  final PetModel petModel = PetModel();

  bool signedIn = false;
  bool _loading = false;

  List<Subject> subjects = [];
  List<Task> tasks = [];
  List<Group> groups = [];

  Set<int> _kTask = {};
  Set<int> _kSubject = {};
  Timer? _deb;
  Timer? _poll;

  // Compatibility getters
  String get uid => profile.uid;
  set uid(String v) => profile.uid = v;

  String get user => profile.displayName;
  set user(String v) => profile.displayName = v;

  String get email => profile.email;
  set email(String v) => profile.email = v;

  bool get onboarded => profile.onboarded;
  set onboarded(bool v) => profile.onboarded = v;

  int get coins => profile.coins;
  set coins(int v) => profile.coins = v;

  int get early => profile.early;
  set early(int v) => profile.early = v;

  int get helped => profile.helped;
  set helped(int v) => profile.helped = v;

  int get mode => profile.themeMode;
  set mode(int v) {
    profile.themeMode = v;
    _saveMode(v);
  }

  List<String> get owned => profile.owned;
  set owned(List<String> v) => profile.owned = v;

  List<String> get equipped => profile.equipped;
  set equipped(List<String> v) => profile.equipped = v;

  bool isEquipped(String name) => profile.equipped.contains(name);
  bool isOwned(String name) => profile.owned.contains(name);

  bool _unreadNotifications = true;
  bool get hasUnreadNotifications => _unreadNotifications;
  void markNotificationsRead() {
    _unreadNotifications = false;
    notifyListeners();
  }
  void resetNotificationsRead() {
    _unreadNotifications = true;
  }

  String get petType => petModel.type;
  set petType(String v) => petModel.type = v;

  String get petName => petModel.name;
  set petName(String v) => petModel.name = v;

  int get lvl => petModel.level;
  set lvl(int v) => petModel.level = v;

  int get xp => petModel.xp;
  set xp(int v) => petModel.xp = v;

  bool get isPetSad {
    final now = today;
    final overdueTask = tasks.any((t) => !t.done && day(t.due).isBefore(now));
    final overdueQuest = groups.any((g) => g.isSad);
    return overdueTask || overdueQuest;
  }

  String get currentPetAsset => isPetSad ? petModel.idleAsset : petModel.happyAsset;

  String get pet => currentPetAsset;
  String get petHappy => petModel.happyAsset;

  DateTime get today => day(DateTime.now());

  // Welcome / sign in / sign up (signed out) are always light.
  bool get dark =>
      signedIn &&
          (mode == 2 ||
              (mode == 1 &&
                  WidgetsBinding.instance.platformDispatcher
                      .platformBrightness ==
                      Brightness.dark));

  int get questsDone =>
      groups.fold(0, (a, g) => a + g.quests.where((q) => q.rewarded).length);

  Subject sub(int id) =>
      subjects.firstWhere((s) => s.id == id, orElse: () => Subject(0, '—', '', 0));

  double progress(Iterable<Task> l) =>
      l.isEmpty ? 0 : l.where((t) => t.done).length / l.length;

  Group? group(String id) {
    for (final g in groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  Quest? questOf(Group g, String id) {
    for (final q in g.quests) {
      if (q.id == id) return q;
    }
    return null;
  }

  /// Remembers the Light/System/Dark choice on this device.
  Future<void> loadLocalPrefs() async {
    try {
      final p = await SharedPreferences.getInstance();
      final m = p.getInt('theme_mode');
      if (m != null && m >= 0 && m <= 2) profile.themeMode = m;
    } catch (_) {}
  }

  void _saveMode(int v) {
    SharedPreferences.getInstance()
        .then((p) => p.setInt('theme_mode', v))
        .catchError((_) => false);
  }

  /// Rebuilds the UI without triggering a Supabase sync.
  void refreshTheme() => super.notifyListeners();

  Future<void> loadAll() async {
    final u = sb.auth.currentUser;
    if (u == null) return;
    _loading = true;
    try {
      uid = u.id;
      email = u.email ?? '';
      final p = await sb.from('profiles').select().eq('id', uid).single();
      user = (p['display_name'] as String?) ?? '';
      petType = (p['pet_type'] as String?) ?? 'cat';
      petName = (p['pet_name'] as String?) ?? 'Mochi';
      onboarded = (p['onboarded'] as bool?) ?? false;
      xp = (p['xp'] as int?) ?? 0;
      lvl = (p['lvl'] as int?) ?? 1;
      coins = (p['coins'] as int?) ?? 0;
      early = (p['early'] as int?) ?? 0;
      helped = (p['helped'] as int?) ?? 0;
      mode = (p['theme_mode'] as int?) ?? 1;
      owned = List<String>.from((p['owned'] as List?) ?? ['Cozy Rug']);
      equipped = List<String>.from((p['equipped'] as List?) ?? ['Cozy Rug']);

      subjects = [
        for (final r in await sb.from('subjects').select().eq('owner_id', uid))
          Subject.fromRow(Map<String, dynamic>.from(r as Map))
      ];
      _kSubject = subjects.map((s) => s.id).toSet();
      tasks = [
        for (final r in await sb.from('tasks').select().eq('owner_id', uid))
          Task.fromRow(Map<String, dynamic>.from(r as Map))
      ];
      _kTask = tasks.map((t) => t.id).toSet();

      if (subjects.isEmpty) {
        subjects = [
          Subject(DateTime.now().millisecondsSinceEpoch, 'GEN', 'General', 0)
        ];
      }
      await refreshGroups(quiet: true);
      signedIn = true;
      _poll?.cancel();
      _poll = Timer.periodic(
        const Duration(seconds: 20),
            (_) => refreshGroups(),
      );
    } finally {
      _loading = false;
    }
    notifyListeners();
  }

  Future<void> refreshGroups({bool quiet = false}) async {
    try {
      final rows = await sb
          .from('groups')
          .select('*, group_members(user_id, display_name, role), quests(*, quest_tasks(*))')
          .order('created_at');
      groups = [
        for (final r in rows)
          Group.fromRow(Map<String, dynamic>.from(r as Map))
      ];
      for (final g in groups) {
        await GroupService.loadQuestFlags(g);
      }
      if (!quiet) super.notifyListeners();
    } catch (_) {}
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _deb?.cancel();
    _deb = Timer(const Duration(milliseconds: 500), _sync);
  }

  void change(VoidCallback f) {
    f();
    notifyListeners();
  }

  Future<void> _sync() async {
    if (!signedIn || _loading || uid.isEmpty) return;
    try {
      await sb.from('profiles').update({
        'display_name': user,
        'pet_type': petType,
        'pet_name': petName,
        'onboarded': onboarded,
        'xp': xp,
        'lvl': lvl,
        'coins': coins,
        'early': early,
        'helped': helped,
        'theme_mode': mode,
        'owned': owned,
        'equipped': equipped,
      }).eq('id', uid);

      if (subjects.isNotEmpty) {
        await sb.from('subjects').upsert([for (final x in subjects) x.row(uid)]);
      }
      if (tasks.isNotEmpty) {
        await sb.from('tasks').upsert([for (final x in tasks) x.row(uid)]);
      }
      final gone = _kTask.difference(tasks.map((t) => t.id).toSet());
      if (gone.isNotEmpty) {
        await sb.from('tasks').delete().inFilter('id', gone.toList());
      }
      _kTask = tasks.map((t) => t.id).toSet();

      final goneSubjects =
      _kSubject.difference(subjects.map((s) => s.id).toSet());
      if (goneSubjects.isNotEmpty) {
        await sb.from('subjects').delete().inFilter('id', goneSubjects.toList());
      }
      _kSubject = subjects.map((s) => s.id).toSet();
    } catch (_) {}
  }

  void reset() {
    _poll?.cancel();
    _deb?.cancel();
    uid = user = email = '';
    petType = 'cat';
    petName = 'Mochi';
    signedIn = false;
    onboarded = false;
    xp = 0;
    lvl = 1;
    coins = 0;
    early = 0;
    helped = 0;
    subjects = [];
    tasks = [];
    groups = [];
    owned = ['Cozy Rug'];
    equipped = ['Cozy Rug'];
    _unreadNotifications = true;
    _kSubject = {};
    super.notifyListeners();
  }
}

final app = AppState();