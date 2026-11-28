import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';

bool get dk => app.dark;
Color get bg => dk ? Color(0xFF1D1726) : Color(0xFFFAF8F3);
Color get card => dk ? Color(0xFF2A2236) : Colors.white;
Color get ink => dk ? Color(0xFFEADCFF) : Color(0xFF4B2D67);
Color get sub => dk ? Color(0xFFB9A3D6) : Color(0xFF7A5C9A);
Color get soft => dk ? Color(0xFF3A2D4D) : Color(0xFFECE3F7);
Color get soft2 => dk ? Color(0xFF45345A) : Color(0xFFE2D4F2);
Color get line => dk ? Color(0xFF3D3050) : Color(0xFFEADFF0);
Color get pr => Color(0xFF8B62B0);
Color get pr2 => Color(0xFFA47CC6);
const palette = [Color(0xFFB18FD6), Color(0xFFE08FB0), Color(0xFFF2B27A), Color(0xFF9CCB7E), Color(0xFF8FB5C9), Color(0xFFA8D8F0)];
TextStyle get h1 => TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: ink);
TextStyle get b1 => TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ink);
TextStyle get s1 => TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sub);
const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String fmt(DateTime d) => '${months[d.month - 1]} ${d.day}, ${d.year}';
DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);

// ───────── Data ─────────
SupabaseClient get sb => Supabase.instance.client;
DateTime pd(dynamic s) => DateTime.parse(s as String);
String ds(DateTime d) => d.toIso8601String().substring(0, 10);

class Subject {
  int id; String code, name; int color;
  Subject(this.id, this.code, this.name, this.color);
  Map<String, dynamic> row(String uid) => {'id': id, 'owner_id': uid, 'code': code, 'name': name, 'color': color};
  factory Subject.fromRow(Map m) => Subject(m['id'], m['code'], m['name'], m['color']);
}
class Task {
  int id, subject, priority; String title, note; DateTime due; bool done, paid;
  Task(this.id, this.title, this.subject, this.due, {this.priority = 1, this.note = '', this.done = false, this.paid = false});
  Map<String, dynamic> row(String uid) => {'id': id, 'owner_id': uid, 'subject_id': subject, 'title': title, 'note': note, 'priority': priority, 'due_date': ds(due), 'done': done, 'paid': paid};
  factory Task.fromRow(Map m) => Task(m['id'], m['title'], m['subject_id'] ?? 0, pd(m['due_date']), priority: m['priority'], note: m['note'] ?? '', done: m['done'], paid: m['paid']);
}
class Member {
  String id, name, role; Member(this.id, this.name, this.role);
}
class QuestTask {
  String id, title, who, desc; DateTime due; int pri; bool done, paid;
  QuestTask(this.id, this.title, this.who, this.due, {this.desc = '', this.pri = 1, this.done = false, this.paid = false});
  factory QuestTask.fromRow(Map m) => QuestTask(m['id'], m['title'], m['assigned_to'] ?? '', pd(m['due_date']), desc: m['description'] ?? '', pri: m['priority'], done: m['done'], paid: m['paid']);
}
class Quest {
  String id, title, desc; DateTime start, due; int pri; bool rewarded; List<QuestTask> tasks;
  Quest(this.id, this.title, this.start, this.due, {this.desc = '', this.pri = 1, this.rewarded = false, List<QuestTask>? tasks}) : tasks = tasks ?? [];
  bool get complete => tasks.isNotEmpty && tasks.every((t) => t.done);
  double get progress => tasks.isEmpty ? 0 : tasks.where((t) => t.done).length / tasks.length;
  factory Quest.fromRow(Map m) => Quest(m['id'], m['title'], pd(m['start_date']), pd(m['due_date']), desc: m['description'] ?? '', pri: m['priority'], rewarded: m['rewarded'],
      tasks: [for (final x in m['quest_tasks']) QuestTask.fromRow(x)]);
}
class Group {
  String id, name, code, desc, petType, petName; int lvl, xp; List<Member> members; List<Quest> quests;
  Group(this.id, this.name, this.code, {this.desc = '', this.petType = 'cat', this.petName = 'Mochi', this.lvl = 1, this.xp = 0, List<Member>? members, List<Quest>? quests})
      : members = members ?? [], quests = quests ?? [];
  String get pet => 'assets/${petType}_idle.png';
  List<Quest> get active => quests.where((q) => !q.complete).toList();
  String nameOf(String uid) { for (final m in members) { if (m.id == uid) return m.name.isEmpty ? 'Member' : m.name; } return 'Someone'; }
  void addXp(int n) { xp += n; while (xp >= 500) { xp -= 500; lvl++; } }
  factory Group.fromRow(Map m) {
    final mem = [for (final x in m['group_members']) Member(x['user_id'], x['display_name'], x['role'])]..sort((a, b) => a.role == 'leader' ? -1 : b.role == 'leader' ? 1 : 0);
    return Group(m['id'], m['name'], m['code'], desc: m['description'] ?? '', petType: m['pet_type'], petName: m['pet_name'], lvl: m['lvl'], xp: m['xp'],
        members: mem, quests: [for (final q in m['quests']) Quest.fromRow(q)]);
  }
}
class GroupDraft { final String name, desc; GroupDraft(this.name, this.desc); }

class AppState extends ChangeNotifier {
  String uid = '', user = '', email = '', petType = 'cat', petName = 'Mochi';
  bool signedIn = false, onboarded = false, _loading = false;
  int xp = 0, lvl = 1, coins = 0, early = 0, helped = 0, mode = 1; // mode: 0 light, 1 system, 2 dark
  List<Subject> subjects = []; List<Task> tasks = []; List<Group> groups = []; List<String> owned = ['Cozy Rug'];
  Set<int> _kSub = {}, _kTask = {}; Timer? _deb, _poll;
  DateTime get today => day(DateTime.now());
  bool get dark => mode == 2 || (mode == 1 && WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark);
  String get pet => 'assets/${petType}_idle.png';
  String get petHappy => 'assets/${petType}_happy.png';
  int get questsDone => groups.fold(0, (a, g) => a + g.quests.where((q) => q.rewarded).length);
  Subject sub(int id) => subjects.firstWhere((s) => s.id == id, orElse: () => Subject(0, '—', '', 0));
  double progress(Iterable<Task> l) => l.isEmpty ? 0 : l.where((t) => t.done).length / l.length;
  Group? group(String id) { for (final g in groups) { if (g.id == id) return g; } return null; }
  Quest? questOf(Group g, String id) { for (final q in g.quests) { if (q.id == id) return q; } return null; }

  // ----- load / sync -----
  Future<void> loadAll() async {
    final u = sb.auth.currentUser; if (u == null) return;
    _loading = true;
    try {
      uid = u.id; email = u.email ?? '';
      final p = await sb.from('profiles').select().eq('id', uid).single();
      user = p['display_name'] ?? ''; petType = p['pet_type']; petName = p['pet_name']; onboarded = p['onboarded'];
      xp = p['xp']; lvl = p['lvl']; coins = p['coins']; early = p['early']; helped = p['helped']; mode = p['theme_mode'];
      owned = List<String>.from(p['owned']);
      subjects = [for (final r in await sb.from('subjects').select().eq('owner_id', uid)) Subject.fromRow(r)];
      tasks = [for (final r in await sb.from('tasks').select().eq('owner_id', uid)) Task.fromRow(r)];
      _kSub = subjects.map((s) => s.id).toSet(); _kTask = tasks.map((t) => t.id).toSet();
      if (subjects.isEmpty) subjects = [Subject(DateTime.now().millisecondsSinceEpoch, 'GEN', 'General', 0)];
      await refreshGroups(quiet: true);
      signedIn = true;
      _poll?.cancel(); _poll = Timer.periodic(Duration(seconds: 20), (_) => refreshGroups());
    } finally { _loading = false; }
    notifyListeners();
  }

  Future<void> refreshGroups({bool quiet = false}) async {
    try {
      final rows = await sb.from('groups').select('*, group_members(user_id, display_name, role), quests(*, quest_tasks(*))').order('created_at');
      groups = [for (final r in rows) Group.fromRow(r)];
      if (!quiet) super.notifyListeners();
    } catch (_) {}
  }

  @override
  void notifyListeners() { super.notifyListeners(); _deb?.cancel(); _deb = Timer(Duration(milliseconds: 500), _sync); }
  void change(VoidCallback f) { f(); notifyListeners(); }

  Future<void> _sync() async {
    if (!signedIn || _loading || uid.isEmpty) return;
    try {
      await sb.from('profiles').update({'display_name': user, 'pet_type': petType, 'pet_name': petName, 'onboarded': onboarded, 'xp': xp, 'lvl': lvl,
        'coins': coins, 'early': early, 'helped': helped, 'theme_mode': mode, 'owned': owned}).eq('id', uid);
      if (subjects.isNotEmpty) await sb.from('subjects').upsert([for (final x in subjects) x.row(uid)]);
      if (tasks.isNotEmpty) await sb.from('tasks').upsert([for (final x in tasks) x.row(uid)]);
      final gone = _kTask.difference(tasks.map((t) => t.id).toSet());
      if (gone.isNotEmpty) await sb.from('tasks').delete().inFilter('id', gone.toList());
      _kTask = tasks.map((t) => t.id).toSet(); _kSub = subjects.map((s) => s.id).toSet();
    } catch (_) {}
  }

  void reset() {
    _poll?.cancel(); _deb?.cancel();
    uid = user = email = ''; petType = 'cat'; petName = 'Mochi'; signedIn = false; onboarded = false;
    xp = 0; lvl = 1; coins = 0; early = 0; helped = 0; subjects = []; tasks = []; groups = []; owned = ['Cozy Rug']; _kSub = {}; _kTask = {};
    super.notifyListeners();
  }

  // ----- personal XP -----
  bool gain(int n) { coins += 10; xp += n; if (xp >= 500) { xp -= 500; lvl++; return true; } return false; }
  /// Returns true when the pet levelled up. XP is only paid once per task.
  bool toggle(Task t) {
    t.done = !t.done; var up = false;
    if (t.done && !t.paid) { t.paid = true; if (!t.due.isBefore(today)) early++; up = gain(40); }
    notifyListeners(); return up;
  }

  // ----- groups -----
  Future<Group?> createGroup(String name, String desc, String pt, String pn) async {
    final id = await sb.rpc('create_group', params: {'p_name': name, 'p_desc': desc, 'p_pet_type': pt, 'p_pet_name': pn});
    await refreshGroups(); return group(id as String);
  }
  Future<Group?> joinGroup(String code) async {
    final id = await sb.rpc('join_group', params: {'p_code': code});
    await refreshGroups(); return group(id as String);
  }
  Future<void> leaveGroup(Group g) async {
    await sb.from('group_members').delete().eq('group_id', g.id).eq('user_id', uid);
    groups.removeWhere((x) => x.id == g.id); notifyListeners();
  }
  Future<void> addQuest(Group g, String title, String desc, DateTime s, DateTime d, int pri) async {
    await sb.from('quests').insert({'group_id': g.id, 'title': title, 'description': desc, 'start_date': ds(s), 'due_date': ds(d), 'priority': pri});
    await refreshGroups();
  }
  Future<void> addQuestTask(Quest q, String title, String who, DateTime due, String desc, int pri) async {
    await sb.from('quest_tasks').insert({'quest_id': q.id, 'title': title, 'description': desc, 'assigned_to': who, 'due_date': ds(due), 'priority': pri});
    await refreshGroups();
  }
  /// Local state changes first (instant UI), then it is written to Supabase. Returns true on pet level-up.
  Future<bool> toggleQ(Group g, Quest q, QuestTask t) async {
    t.done = !t.done; var up = false, qr = false; var addG = 0;
    if (t.done && !t.paid) { t.paid = true; addG += 40; if (t.who == uid) { helped++; up = gain(40); } }
    if (q.complete && !q.rewarded) { q.rewarded = true; addG += 100; coins += 30; qr = true; }
    g.addXp(addG); notifyListeners();
    try {
      await sb.from('quest_tasks').update({'done': t.done, 'paid': t.paid}).eq('id', t.id);
      if (qr) await sb.from('quests').update({'rewarded': true}).eq('id', q.id);
      if (addG > 0) await sb.rpc('add_group_xp', params: {'p_group': g.id, 'p_amount': addG});
    } catch (_) {}
    return up;
  }
}

final app = AppState();

// ───────── App ─────────
final navKey = GlobalKey<NavigatorState>();

bool _entering = false;
Future<void> _enter() async {
  if (_entering || app.signedIn || sb.auth.currentSession == null) return;
  _entering = true;
  try {
    await app.loadAll().timeout(Duration(seconds: 15));
  } catch (e, st) {
    debugPrint('loadAll failed: $e\n$st');
    _entering = false;
    return;
  }
  _entering = false;
  navKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => app.onboarded ? Shell() : PickPet()), (_) => false);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Supabase.initialize(url: kSupabaseUrl, anonKey: kSupabaseAnonKey);
  } catch (e, st) {
    debugPrint('Supabase init failed: $e\n$st');
  }
  runApp(QuestieApp());
  sb.auth.onAuthStateChange.listen((d) {
    debugPrint('AUTH EVENT: ${d.event} hasSession=${d.session != null}');
    if (d.event == AuthChangeEvent.signedIn || d.event == AuthChangeEvent.initialSession) _enter();
  }, onError: (e) { debugPrint('AUTH ERROR: $e'); });
  _enter();
}

void rebuildAll() { void v(Element e) { e.markNeedsBuild(); e.visitChildren(v); } WidgetsBinding.instance.rootElement?.visitChildren(v); }

class QuestieApp extends StatelessWidget {
  QuestieApp({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: app, builder: (_, __) {
    final b = app.dark ? Brightness.dark : Brightness.light;
    return MaterialApp(title: 'Questie', debugShowCheckedModeBanner: false, navigatorKey: navKey,
        theme: ThemeData(useMaterial3: true, brightness: b, scaffoldBackgroundColor: bg, colorScheme: ColorScheme.fromSeed(seedColor: pr, brightness: b, surface: bg)),
        home: app.signedIn ? (app.onboarded ? Shell() : PickPet()) : Splash());
  });
}

// ───────── Shared widgets ─────────
InputDecoration dec(String hint, {Widget? prefix, Widget? suffix}) => InputDecoration(
    hintText: hint, hintStyle: s1, filled: true, fillColor: card, prefixIcon: prefix, suffixIcon: suffix,
    contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: pr)));

Widget lbl(String t) => Padding(padding: EdgeInsets.only(top: 14, bottom: 6), child: Text(t, style: b1));

class Pb extends StatelessWidget {
  final double v; Pb(this.v, {super.key});
  @override
  Widget build(BuildContext c) => Padding(
      padding: EdgeInsets.only(top: 6),
      child: ClipRRect(borderRadius: BorderRadius.circular(9),
          child: LinearProgressIndicator(value: v.clamp(0, 1).toDouble(), minHeight: 8, backgroundColor: soft, color: pr)));
}

class Btn extends StatelessWidget {
  final String t;
  final VoidCallback f;
  final bool outline;
  Btn(this.t, this.f, {super.key, this.outline = false});

  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: SizedBox(
      width: double.infinity,
      height: 50,
      child: GestureDetector(
        onTap: f,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: outline
                ? null
                : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [pr2, pr],
            ),
            color: outline ? card : null,
            border: outline ? Border.all(color: line) : null,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            t,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: outline ? ink : Colors.white,
            ),
          ),
        ),
      ),
    ),
  );
}

class Card2 extends StatelessWidget {
  final Widget child; final VoidCallback? onTap; final Color? color;
  Card2({super.key, required this.child, this.onTap, this.color});
  @override
  Widget build(BuildContext c) => GestureDetector(onTap: onTap,
      child: Container(width: double.infinity, margin: EdgeInsets.only(bottom: 10), padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: color ?? card, border: Border.all(color: line), borderRadius: BorderRadius.circular(16)), child: child));
}

class IconBox extends StatelessWidget {
  final Widget child; final Color? bg2; IconBox(this.child, {super.key, this.bg2});
  @override
  Widget build(BuildContext c) => Container(width: 40, height: 40, alignment: Alignment.center,
      decoration: BoxDecoration(color: bg2 ?? soft, borderRadius: BorderRadius.circular(12)), child: child);
}

class Seg extends StatelessWidget {
  final List<String> o; final int i; final ValueChanged<int> f;
  Seg(this.o, this.i, this.f, {super.key});
  @override
  Widget build(BuildContext c) => Container(
      margin: EdgeInsets.only(bottom: 12), padding: EdgeInsets.all(3),
      decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(99)),
      child: Row(children: [
        for (var k = 0; k < o.length; k++)
          Expanded(child: GestureDetector(onTap: () => f(k),
              child: Container(padding: EdgeInsets.symmetric(vertical: 9), alignment: Alignment.center,
                  decoration: BoxDecoration(color: k == i ? pr : null, borderRadius: BorderRadius.circular(99)),
                  child: Text(o[k], style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: k == i ? Colors.white : ink)))))
      ]));
}

Widget page(BuildContext c, String title, List<Widget> kids, {Widget? action, Widget? bottom, Widget? fab, bool automaticBack = true}) => Scaffold(
    backgroundColor: bg, floatingActionButton: fab,
    appBar: AppBar(backgroundColor: bg, elevation: 0, scrolledUnderElevation: 0, centerTitle: false,
        automaticallyImplyLeading: false, leading: automaticBack && Navigator.canPop(c) ? BackButton(color: pr) : null,
        title: Text(title, style: h1), actions: [if (action != null) action, SizedBox(width: 8)]),
    body: ListView(padding: EdgeInsets.fromLTRB(18, 4, 18, 24), children: kids),
    bottomNavigationBar: bottom == null ? null : SafeArea(child: Padding(padding: EdgeInsets.fromLTRB(18, 0, 18, 12), child: bottom)));

void push(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));
void root(BuildContext c, Widget w) => Navigator.pushAndRemoveUntil(c, MaterialPageRoute(builder: (_) => w), (_) => false);

void levelUp(BuildContext c) => showDialog(
    context: c,
    builder: (_) => Dialog(backgroundColor: bg, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(padding: EdgeInsets.all(22), child: Column(mainAxisSize: MainAxisSize.min, children: [
          Image.asset(app.petHappy, height: 130),
          Text('Level Up!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: ink)),
          Text('${app.petName} reached Level ${app.lvl}! ♡', style: s1),
          Btn('Continue', () => Navigator.pop(c))]))));

void toggleTask(BuildContext c, Task t) { if (app.toggle(t)) levelUp(c); }

// ───────── Onboarding ─────────
class Splash extends StatelessWidget {
  Splash({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(body: SafeArea(child: Padding(padding: EdgeInsets.all(18), child: Column(children: [
    Spacer(), Image.asset('assets/logo.png', width: 170), SizedBox(height: 8),
    Text('plan • focus • achieve', style: TextStyle(color: sub, fontSize: 15)), Spacer(),
    Btn('Get Started', () => push(c, AuthPage(signup: true))),
    TextButton(onPressed: () => push(c, AuthPage()), child: Text('Sign in', style: b1))]))));
}

class AuthPage extends StatefulWidget {
  final bool signup; AuthPage({super.key, this.signup = false});
  @override
  State<AuthPage> createState() => _AuthPageState();
}
class _AuthPageState extends State<AuthPage> {
  final nm = TextEditingController(), em = TextEditingController(), pw = TextEditingController(), pw2 = TextEditingController();
  bool hide = true, busy = false;
  Future<void> go() async {
    final e = em.text.trim().toLowerCase();
    if (widget.signup) {
      if (nm.text.trim().isEmpty) return snack(context, 'Please enter a display name');
      if (!e.contains('@') || !e.contains('.')) return snack(context, 'Enter a valid email');
      if (pw.text.length < 8) return snack(context, 'Password needs at least 8 characters');
      if (pw.text != pw2.text) return snack(context, 'Passwords do not match');
    } else if (e.isEmpty || pw.text.isEmpty) { return snack(context, 'Enter your email and password'); }
    setState(() => busy = true);
    try {
      if (widget.signup) {
        final r = await sb.auth.signUp(email: e, password: pw.text, data: {'name': nm.text.trim()});
        if (r.session == null && mounted) snack(context, 'Check your email to confirm your account, then sign in.');
      } else { await sb.auth.signInWithPassword(email: e, password: pw.text); }
    } on AuthException catch (x) { if (mounted) snack(context, x.message); }
    catch (_) { if (mounted) snack(context, 'Something went wrong. Check your connection.'); }
    if (mounted) setState(() => busy = false);
  }
  Future<void> google() async {
    debugPrint('GOOGLE: starting OAuth');
    try { await sb.auth.signInWithOAuth(OAuthProvider.google, redirectTo: kIsWeb ? Uri.base.origin : 'io.supabase.questie://login-callback/'); }
    catch (e) { debugPrint('GOOGLE ERROR: $e'); if (mounted) snack(context, 'Google sign-in failed: $e'); }
  }
  Widget eye() => IconButton(onPressed: () => setState(() => hide = !hide), icon: Icon(hide ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: pr));
  @override
  Widget build(BuildContext c) {
    final su = widget.signup;
    return Scaffold(body: SafeArea(child: ListView(padding: EdgeInsets.all(20), children: [
      SizedBox(height: 24), Text(su ? 'Sign Up' : 'Welcome back!', style: h1.copyWith(fontSize: 28)),
      Text(su ? 'Start growing with Questie ♡' : 'Let’s get back on track ♡', style: s1.copyWith(fontSize: 14)),
      Align(alignment: Alignment.centerRight, child: Image.asset('assets/pair.png', height: 56)),
      if (su) ...[lbl('Display name'), TextField(controller: nm, decoration: dec('Aeri', prefix: Icon(Icons.person_outline, color: pr)))],
      lbl('Email'), TextField(controller: em, keyboardType: TextInputType.emailAddress, decoration: dec('Enter your email', prefix: Icon(Icons.mail_outline, color: pr))),
      lbl('Password'), TextField(controller: pw, obscureText: hide, decoration: dec(su ? 'At least 8 characters' : '••••••••', prefix: Icon(Icons.lock_outline, color: pr), suffix: eye())),
      if (su) ...[lbl('Confirm password'), TextField(controller: pw2, obscureText: hide, decoration: dec('Repeat password', prefix: Icon(Icons.lock_outline, color: pr), suffix: eye()))],
      Btn(busy ? 'Please wait…' : (su ? 'Create account' : 'Sign in'), busy ? () {} : go),
      Padding(padding: EdgeInsets.all(10), child: Center(child: Text('or', style: s1))),
      Btn('Continue with Google', google, outline: true),
      TextButton(onPressed: () => Navigator.pushReplacement(c, MaterialPageRoute(builder: (_) => AuthPage(signup: !su))),
          child: Text(su ? 'Already have an account? Sign in' : 'Don’t have an account? Sign Up', style: b1))])));
  }
}

class PickPet extends StatefulWidget {
  final GroupDraft? draft; PickPet({super.key, this.draft});
  @override
  State<PickPet> createState() => _PickPetState();
}
class _PickPetState extends State<PickPet> {
  late String type = app.petType;
  late final name = TextEditingController(text: widget.draft == null ? app.petName : 'Mochi');
  bool busy = false;
  @override
  Widget build(BuildContext c) => page(c, 'Choose your companion', [
    Text('Pick a buddy to grow with you.', style: s1), SizedBox(height: 14),
    Row(children: [for (final t in ['dog', 'cat']) Expanded(child: GestureDetector(onTap: () => setState(() => type = t),
        child: Container(margin: EdgeInsets.all(5), padding: EdgeInsets.all(14),
            decoration: BoxDecoration(color: type == t ? soft : card, border: Border.all(color: line), borderRadius: BorderRadius.circular(18)),
            child: Column(children: [Image.asset('assets/${t}_idle.png', height: 110), SizedBox(height: 8), Text(t == 'dog' ? 'Dog' : 'Cat', style: b1),
              Icon(type == t ? Icons.radio_button_checked : Icons.radio_button_off, color: pr)]))))]),
    lbl('Give your pet a name:'), TextField(controller: name, decoration: dec('Mochi')), SizedBox(height: 14),
    Card2(color: soft, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('☆  Earn XP when you finish tasks', style: s1), SizedBox(height: 6), Text('♡  Grow together at your own pace', style: s1)])),
  ], bottom: Btn('Continue', () async {
    if (busy) return;
    final n = name.text.trim().isEmpty ? 'Mochi' : name.text.trim(), d = widget.draft;
    if (d != null) {
      busy = true;
      try { final g = await app.createGroup(d.name, d.desc, type, n); if (g != null && c.mounted) push(c, GroupCreated(g)); }
      catch (_) { if (c.mounted) snack(c, 'Could not create the group. Check your connection.'); }
      busy = false;
    } else { app.change(() { app.petType = type; app.petName = n; app.onboarded = true; app.signedIn = true; }); root(c, Shell()); }
  }));
}

// ───────── Shell with bottom nav ─────────
class Shell extends StatefulWidget {
  Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;
  @override
  Widget build(BuildContext c) {
    const items = [
      (Icons.home_outlined, 'Home'),
      (Icons.checklist, 'Tasks'),
      (Icons.group_outlined, 'Groups'),
      (Icons.pets, 'Pet'),
    ];
    return Scaffold(
      body: ListenableBuilder(
        listenable: app,
        builder: (_, __) => IndexedStack(
          index: i,
          children: [HomePage(), TasksPage(), GroupsPage(), PetPage()],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: card,
          border: Border(top: BorderSide(color: line)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Row(
              children: [
                for (var k = 0; k < 4; k++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => i = k),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: i == k ? soft : null,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(items[k].$1, color: i == k ? pr : sub),
                            Text(
                              items[k].$2,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: i == k ? pr : sub,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────── Home ─────────
class HomePage extends StatelessWidget {
  HomePage({super.key});
  @override
  Widget build(BuildContext c) {
    final h = DateTime.now().hour, t = app.tasks, done = t.where((x) => x.done).length;
    final up = t.where((x) => !x.done).toList()..sort((a, b) => a.due.compareTo(b.due));
    final aq = [for (final g in app.groups) for (final q in g.active) (g, q)];
    return Scaffold(body: SafeArea(child: ListView(padding: EdgeInsets.all(18), children: [
      Row(children: [Image.asset('assets/logo.png', height: 40), Spacer(),
        IconButton(onPressed: () => push(c, CalendarPage()), icon: Icon(Icons.notifications_none, color: pr)),
        IconButton(onPressed: () => push(c, SettingsPage()), icon: Icon(Icons.settings_outlined, color: pr))]),
      Text('Good ${h < 12 ? 'morning' : h < 18 ? 'afternoon' : 'evening'}, ${app.user}!', style: h1.copyWith(fontSize: 26)),
      Text('Every little step counts. ♡', style: s1),
      SizedBox(height: 12),
      Container(padding: EdgeInsets.all(14), margin: EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(gradient: LinearGradient(colors: [soft, soft2]), borderRadius: BorderRadius.circular(20)),
          child: Row(children: [Image.asset(app.pet, height: 96), SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(app.petName, style: h1),
            Container(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2), decoration: BoxDecoration(color: pr, borderRadius: BorderRadius.circular(99)),
                child: Text('Level ${app.lvl}', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800))),
            SizedBox(height: 6), Text('${app.xp} / 500 XP • ${500 - app.xp} XP to Level ${app.lvl + 1}', style: s1.copyWith(fontSize: 10)),
            Pb(app.xp / 500)]))])),
      Card2(child: Column(children: [
        Row(children: [IconBox(Icon(Icons.event_available, color: pr)), SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Today’s focus', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: ink)), Text('$done of ${t.length} tasks completed', style: s1)])),
          Text('${(app.progress(t) * 100).round()}%', style: b1)]),
        Pb(app.progress(t))])),
      Row(children: [Text('Ongoing Quests', style: b1), Spacer(), Text('View All ›', style: s1)]), SizedBox(height: 8),
      if (aq.isEmpty) Text('No quests yet — create a group to start one.', style: s1),
      for (final e in aq.take(2)) Card2(onTap: () => push(c, QuestDetails(e.$1, e.$2)), child: Column(children: [
        Row(children: [IconBox(Icon(Icons.group_outlined, color: pr)), SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(e.$2.title, style: b1), Text('Group Quest • ${e.$1.name}', style: s1)])),
          Text('${e.$2.tasks.where((t) => t.done).length}/${e.$2.tasks.length} tasks', style: s1)]), Pb(e.$2.progress)])),
      Row(children: [Text('Coming Up', style: b1), Spacer(),
        GestureDetector(onTap: () => push(c, CalendarPage()), child: Text('View Calendar ›', style: s1))]), SizedBox(height: 8),
      for (final x in up.take(2)) Card2(onTap: () => push(c, TaskDetails(x)), child: Row(children: [
        IconBox(Icon(Icons.description_outlined, color: pr, size: 20)), SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(x.title, style: b1), Text(fmt(x.due), style: s1)])),
        Chip(label: Text(rel(x.due), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)), backgroundColor: x.due.difference(app.today).inDays <= 1 ? Color(0xFFFBE0E3) : soft, side: BorderSide.none, padding: EdgeInsets.zero)]))
    ])));
  }
}

String rel(DateTime d) { final n = d.difference(app.today).inDays; return n < 0 ? 'Overdue' : n == 0 ? 'Today' : n == 1 ? 'Tomorrow' : '${months[d.month - 1]} ${d.day}'; }

// ───────── Tasks ─────────
class TasksPage extends StatefulWidget {
  TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  int tab = 0;
  Widget row(Task t) => Card2(onTap: () => push(context, TaskDetails(t)), child: Row(children: [
    GestureDetector(onTap: () => toggleTask(context, t),
        child: Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, color: t.done ? pr : null, border: Border.all(color: t.done ? pr : line, width: 2)),
            child: t.done ? Icon(Icons.check, size: 14, color: Colors.white) : null)),
    SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.title, style: b1), Text(app.sub(t.subject).code, style: s1)]))]));
  @override
  Widget build(BuildContext c) {
    final l = app.tasks.where((t) => tab == 0 || (tab == 2) == t.done).toList();
    final td = l.where((t) => !t.due.isAfter(app.today)), wk = l.where((t) => t.due.isAfter(app.today));
    return page(c, 'Tasks', [
      Seg(['All', 'To do', 'Done'], tab, (k) => setState(() => tab = k)),
      Text('Today', style: b1), SizedBox(height: 8), ...td.map(row),
      SizedBox(height: 6), Text('This week', style: b1), SizedBox(height: 8), ...wk.map(row), if (l.isEmpty) Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Nothing here yet ♡', style: s1))),
    ], action: TextButton(onPressed: () => push(c, SubjectsPage()), child: Text('Subjects', style: b1)),
        fab: FloatingActionButton(backgroundColor: pr, shape: CircleBorder(), onPressed: () => push(c, AddTask()), child: Icon(Icons.add, color: Colors.white)));
  }
}

class AddTask extends StatefulWidget {
  final Task? edit; AddTask({super.key, this.edit});
  @override
  State<AddTask> createState() => _AddTaskState();
}

class _AddTaskState extends State<AddTask> {
  late final title = TextEditingController(text: widget.edit?.title), note = TextEditingController(text: widget.edit?.note);
  late int subj = widget.edit?.subject ?? (app.subjects.isEmpty ? 0 : app.subjects.first.id), pri = widget.edit?.priority ?? 1;
  late DateTime due = widget.edit?.due ?? app.today.add(Duration(days: 1));
  @override
  Widget build(BuildContext c) => page(c, widget.edit == null ? 'Add Task' : 'Edit Task', [
    lbl('Task title *'), TextField(controller: title, decoration: dec('e.g. Study for finals')),
    Row(children: [Expanded(child: lbl('Subject *')), GestureDetector(onTap: () => push(c, AddSubject()), child: Text('Add Subject +', style: s1))]),
    DropdownButtonFormField<int>(value: subj, decoration: dec(''), items: [for (final s in app.subjects) DropdownMenuItem(value: s.id, child: Text(s.code))], onChanged: (v) => setState(() => subj = v!)),
    lbl('Due date'),
    GestureDetector(onTap: () async {
      final d = await showDatePicker(context: c, initialDate: due, firstDate: DateTime(2020), lastDate: DateTime(2035));
      if (d != null) setState(() => due = d);
    }, child: Card2(child: Row(children: [Icon(Icons.calendar_today_outlined, color: pr, size: 18), SizedBox(width: 10), Text(fmt(due), style: b1)]))),
    lbl('Priority'), Seg(['Low', 'Medium', 'High'], pri, (k) => setState(() => pri = k)),
    lbl('Notes (optional)'), TextField(controller: note, maxLines: 4, decoration: dec('Add details or reminders...')),
  ], bottom: Btn('Save Task', () {
    if (title.text.trim().isEmpty) return;
    app.change(() {
      final e = widget.edit;
      if (e != null) { e.title = title.text; e.subject = subj; e.due = due; e.priority = pri; e.note = note.text; }
      else { app.tasks.add(Task(DateTime.now().millisecondsSinceEpoch, title.text, subj, due, priority: pri, note: note.text)); }
    });
    Navigator.pop(c);
  }));
}

class TaskDetails extends StatelessWidget {
  final Task t; TaskDetails(this.t, {super.key});
  @override
  Widget build(BuildContext c) => ListenableBuilder(listenable: app, builder: (_, __) => page(c, 'Task Details', [
    Container(padding: EdgeInsets.all(14), decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [CircleAvatar(backgroundColor: t.done ? pr : pr2, child: Icon(Icons.check, color: Colors.white)), SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.title, style: h1.copyWith(fontSize: 17)), Text('${fmt(t.due)} · ${app.sub(t.subject).code}', style: s1)]))])),
    lbl('Description'), Card2(child: Text(t.note.isEmpty ? '—' : t.note, style: s1.copyWith(color: ink))),
    lbl('Due date'), Card2(child: Row(children: [Icon(Icons.calendar_today_outlined, color: pr, size: 18), SizedBox(width: 10), Text(fmt(t.due), style: b1)])),
    lbl('Priority'), Seg(['Low', 'Medium', 'High'], t.priority, (_) {}),
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      TextButton(onPressed: () => push(c, AddTask(edit: t)), child: Text('Edit task', style: s1)), Text('•', style: s1),
      TextButton(onPressed: () { app.change(() => app.tasks.remove(t)); Navigator.pop(c); }, child: Text('Delete task', style: s1))]),
  ], bottom: Btn(t.done ? 'Mark as to do' : 'Mark as complete', () => toggleTask(c, t))));
}

// ───────── Subjects ─────────
class SubjectsPage extends StatelessWidget {
  SubjectsPage({super.key});
  @override
  Widget build(BuildContext c) => ListenableBuilder(listenable: app, builder: (_, __) => page(c, 'Subjects', [
    for (final s in app.subjects) Builder(builder: (_) {
      final l = app.tasks.where((t) => t.subject == s.id).toList();
      return Card2(onTap: () => push(c, SubjectDetails(s)), child: Row(children: [
        CircleAvatar(radius: 21, backgroundColor: palette[s.color].withOpacity(.35), child: Text(s.code.substring(0, 2), style: b1)), SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.code, style: b1), Text('${l.where((t) => t.done).length} of ${l.length} tasks done', style: s1), Pb(app.progress(l))])),
        Icon(Icons.chevron_right, color: sub)]));
    })
  ], bottom: Btn('+ Add subject', () => push(c, AddSubject()))));
}

class AddSubject extends StatefulWidget {
  AddSubject({super.key});
  @override
  State<AddSubject> createState() => _AddSubjectState();
}

class _AddSubjectState extends State<AddSubject> {
  final code = TextEditingController(), name = TextEditingController();
  int col = 0;
  @override
  Widget build(BuildContext c) => page(c, 'Add Subject', [
    Center(child: Text('Add a subject to keep track of your academic progress! ♡', style: s1, textAlign: TextAlign.center)),
    lbl('Subject code *'), TextField(controller: code, decoration: dec('e.g. CS 211')),
    lbl('Subject name *'), TextField(controller: name, decoration: dec('e.g. Object-Oriented Programming')),
    lbl('Color'),
    Row(children: [for (var k = 0; k < palette.length; k++) GestureDetector(onTap: () => setState(() => col = k),
        child: Container(width: 30, height: 30, margin: EdgeInsets.only(right: 12), decoration: BoxDecoration(color: palette[k], shape: BoxShape.circle),
            child: col == k ? Icon(Icons.check, size: 16, color: Colors.white) : null))]),
    SizedBox(height: 24), Center(child: Image.asset('assets/pair.png', height: 80)),
  ], bottom: Btn('Save Subject', () {
    if (code.text.trim().isEmpty) return;
    app.change(() => app.subjects.add(Subject(DateTime.now().millisecondsSinceEpoch, code.text, name.text, col)));
    Navigator.pop(c);
  }));
}

class SubjectDetails extends StatelessWidget {
  final Subject s; SubjectDetails(this.s, {super.key});
  @override
  Widget build(BuildContext c) => ListenableBuilder(listenable: app, builder: (_, __) {
    final l = app.tasks.where((t) => t.subject == s.id).toList(), d = l.where((t) => t.done).length, p = app.progress(l);
    return page(c, 'Subject Details', [
      Row(children: [Container(width: 60, height: 60, alignment: Alignment.center, decoration: BoxDecoration(color: palette[s.color], borderRadius: BorderRadius.circular(16)),
          child: Text(s.code.substring(0, 2), style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18))), SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.code, style: h1.copyWith(fontSize: 17)), Text(s.name, style: s1), Pb(p)]))]),
      SizedBox(height: 18),
      Row(children: [SizedBox(width: 84, height: 84, child: Stack(fit: StackFit.expand, children: [
        CircularProgressIndicator(value: p, strokeWidth: 9, backgroundColor: soft, color: pr), Center(child: Text('${(p * 100).round()}%', style: b1))])), SizedBox(width: 16),
        Expanded(child: Card2(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('● $d completed', style: s1), SizedBox(height: 6), Text('○ ${l.length - d} remaining', style: s1)])))]),
      lbl('Upcoming Tasks'),
      for (final t in l.where((t) => !t.done)) Card2(onTap: () => push(c, TaskDetails(t)), child: Row(children: [Expanded(child: Text(t.title, style: b1)), Text('Due ${rel(t.due)}', style: s1)])),
    ]);
  });
}

// ───────── Calendar ─────────
class CalendarPage extends StatefulWidget {
  CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime mo = DateTime(app.today.year, app.today.month), sel = app.today;
  @override
  Widget build(BuildContext c) {
    final first = DateTime(mo.year, mo.month, 1), n = DateTime(mo.year, mo.month + 1, 0).day, lead = first.weekday % 7;
    final todays = app.tasks.where((t) => t.due == sel).toList();
    return page(c, 'Calendar', [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(onPressed: () => setState(() => mo = DateTime(mo.year, mo.month - 1)), icon: Icon(Icons.chevron_left, color: pr)),
        Text('${months[mo.month - 1]} ${mo.year}', style: h1.copyWith(fontSize: 16)),
        IconButton(onPressed: () => setState(() => mo = DateTime(mo.year, mo.month + 1)), icon: Icon(Icons.chevron_right, color: pr))]),
      GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: NeverScrollableScrollPhysics(), children: [
        for (final d in ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']) Center(child: Text(d, style: b1.copyWith(fontSize: 12))),
        for (var i = 0; i < lead; i++) SizedBox(),
        for (var d = 1; d <= n; d++) Builder(builder: (_) {
          final date = DateTime(mo.year, mo.month, d), on = date == sel, has = app.tasks.any((t) => t.due == date);
          return GestureDetector(onTap: () => setState(() => sel = date), child: Container(margin: EdgeInsets.all(4), alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: on ? pr : null),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('$d', style: TextStyle(fontWeight: FontWeight.w700, color: on ? Colors.white : ink)),
                if (has) Container(width: 4, height: 4, decoration: BoxDecoration(shape: BoxShape.circle, color: on ? Colors.white : pr2))])));
        })]),
      Row(children: [Expanded(child: Text(fmt(sel), style: b1.copyWith(fontSize: 16))), Text('${todays.length} tasks', style: s1)]), SizedBox(height: 8),
      for (final t in todays) Card2(onTap: () => push(c, TaskDetails(t)), child: Row(children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle, color: palette[app.sub(t.subject).color])), SizedBox(width: 12), Expanded(child: Text(t.title, style: b1)), Icon(Icons.chevron_right, color: sub)])),
      if (todays.isEmpty) Text('Nothing planned ♡', style: s1),
    ]);
  }
}

// ───────── Groups ─────────
void snack(BuildContext c, String m) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));
Widget check(bool on, VoidCallback f) => GestureDetector(onTap: f, child: Container(width: 24, height: 24,
    decoration: BoxDecoration(shape: BoxShape.circle, color: on ? pr : null, border: Border.all(color: on ? pr : line, width: 2)),
    child: on ? Icon(Icons.check, size: 14, color: Colors.white) : null));
Widget dateTile(BuildContext c, DateTime d, ValueChanged<DateTime> f) => Card2(
    onTap: () async { final x = await showDatePicker(context: c, initialDate: d, firstDate: DateTime(2020), lastDate: DateTime(2035)); if (x != null) f(x); },
    child: Row(children: [Icon(Icons.calendar_today_outlined, color: pr, size: 18), SizedBox(width: 10), Text(fmt(d), style: b1)]));
Widget reward(String a, String b) => Container(padding: EdgeInsets.all(10), decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
    child: Column(children: [Text(a, style: b1), Text(b, style: s1)]));
int doneBy(Group g, String id) => g.quests.expand((q) => q.tasks).where((t) => t.who == id && t.done).length;
int allBy(Group g, String id) => g.quests.expand((q) => q.tasks).where((t) => t.who == id).length;
Widget gone(BuildContext c) => page(c, 'Group', [SizedBox(height: 30), Center(child: Text('This group is no longer available.', style: s1))]);

class GroupsPage extends StatelessWidget {
  GroupsPage({super.key});
  @override
  Widget build(BuildContext c) {
    final gs = app.groups;
    return page(c, 'My Groups', [
      if (gs.isEmpty) ...[SizedBox(height: 20), Center(child: Image.asset('assets/pair.png', height: 90)), SizedBox(height: 12),
        Center(child: Text('You’re not in any groups yet!', style: h1.copyWith(fontSize: 18))), SizedBox(height: 6),
        Center(child: Text('Join a group or create one to accomplish tasks together.', style: s1, textAlign: TextAlign.center)), SizedBox(height: 40)]
      else ...[Center(child: Image.asset('assets/pair.png', height: 70)), SizedBox(height: 8),
        Center(child: Text('Your study teams', style: h1.copyWith(fontSize: 18))), SizedBox(height: 12),
        for (final g in gs) Card2(onTap: () => push(c, GroupDetail(g)), child: Row(children: [
          IconBox(Text(g.name.substring(0, g.name.length > 1 ? 2 : 1).toUpperCase(), style: b1)), SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(g.name, style: b1),
            Text('${g.members.length} members • ${g.active.length} active quest${g.active.length == 1 ? '' : 's'}', style: s1)])), Icon(Icons.chevron_right, color: sub)])),
        for (final g in gs) Card2(onTap: () => push(c, PetRoom(g)), child: Column(children: [
          Row(children: [Image.asset(g.pet, height: 38), SizedBox(width: 10), Expanded(child: Text('${g.petName} • ${g.name}', style: b1)), Text('Level ${g.lvl}', style: s1)]), Pb(g.xp / 500)]))],
      Btn('Create group', () => push(c, CreateGroup())),
      Btn('Join with a group code', () => push(c, JoinGroup()), outline: true),
    ], automaticBack: false);
  }
}

class CreateGroup extends StatefulWidget {
  CreateGroup({super.key});
  @override
  State<CreateGroup> createState() => _CreateGroupState();
}
class _CreateGroupState extends State<CreateGroup> {
  final name = TextEditingController(), desc = TextEditingController();
  @override
  Widget build(BuildContext c) => page(c, 'Create Group', [
    Center(child: Text('Get things done, together ♡', style: s1)), SizedBox(height: 10),
    Card2(child: Center(child: Column(children: [Icon(Icons.group_add_outlined, color: pr), Text('Add Group Icon', style: b1.copyWith(color: pr)), Text('(coming soon)', style: s1)]))),
    lbl('Group name *'), TextField(controller: name, decoration: dec('Thesis Team')),
    lbl('Description'), TextField(controller: desc, maxLines: 4, decoration: dec('Tell us more about your group...')),
  ], bottom: Btn('Create group', () {
    if (name.text.trim().isEmpty) return snack(c, 'Please enter a group name');
    push(c, PickPet(draft: GroupDraft(name.text.trim(), desc.text.trim())));
  }));
}

class GroupCreated extends StatelessWidget {
  final Group g; GroupCreated(this.g, {super.key});
  @override
  Widget build(BuildContext c) => Scaffold(body: SafeArea(child: Padding(padding: EdgeInsets.all(18), child: Column(children: [
    Spacer(), Image.asset('assets/pair.png', height: 110), SizedBox(height: 12),
    Text('Group Created!', style: h1.copyWith(fontSize: 30)), Text('Your new group is ready to go. ♡', style: s1), SizedBox(height: 8),
    Text('Share code: ${g.code}', style: b1), Spacer(),
    Btn('Go to Group', () { final n = Navigator.of(c); n.popUntil((r) => r.isFirst); n.push(MaterialPageRoute(builder: (_) => GroupDetail(g))); })]))));
}

class JoinGroup extends StatelessWidget {
  JoinGroup({super.key});
  @override
  Widget build(BuildContext c) {
    final code = TextEditingController();
    return page(c, 'Join Group', [
      Text('Grow as one ♡', style: s1), SizedBox(height: 10), Center(child: Image.asset('assets/pair.png', height: 90)),
      Card2(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [lbl('Group code *'),
        TextField(controller: code, maxLength: 6, textCapitalization: TextCapitalization.characters, decoration: dec('Enter 6-character code')),
        Text('ⓘ Ask your group leader for the code.', style: s1)])),
    ], bottom: Btn('Join group', () async {
      final k = code.text.trim().toUpperCase();
      if (k.length != 6) return snack(c, 'Codes are 6 characters');
      if (app.groups.any((g) => g.code == k)) return snack(c, 'You’re already in that group');
      try {
        final g = await app.joinGroup(k);
        if (g == null || !c.mounted) return;
        final n = Navigator.of(c); n.popUntil((r) => r.isFirst); n.push(MaterialPageRoute(builder: (_) => GroupDetail(g)));
      } on PostgrestException catch (e) { if (c.mounted) snack(c, e.message.contains('not found') ? 'No group with that code' : e.message); }
      catch (_) { if (c.mounted) snack(c, 'Something went wrong. Check your connection.'); }
    }));
  }
}

class GroupDetail extends StatefulWidget {
  final String gid; GroupDetail(Group g, {super.key}) : gid = g.id;
  @override
  State<GroupDetail> createState() => _GroupDetailState();
}
class _GroupDetailState extends State<GroupDetail> {
  int tab = 0;
  @override
  Widget build(BuildContext c) => ListenableBuilder(listenable: app, builder: (_, __) {
    final g = app.group(widget.gid); if (g == null) return gone(c);
    final all = g.quests.expand((q) => q.tasks).toList(), dn = all.where((t) => t.done).length;
    final body = <Widget>[];
    if (tab == 0) {
      body.addAll([
        Card2(onTap: () => push(c, PetRoom(g)), child: Row(children: [Image.asset(g.pet, height: 44), SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${g.petName} • Level ${g.lvl}', style: b1), Pb(g.xp / 500), Text('${g.xp} / 500 XP', style: s1)]))])),
        Text('Quests', style: b1), SizedBox(height: 8),
        if (g.quests.isEmpty) Text('No quests yet. Create your first one!', style: s1),
        for (final q in g.quests) Card2(color: q.complete ? null : soft, onTap: () => push(c, QuestDetails(g, q)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(q.title, style: b1)), if (q.complete) Icon(Icons.emoji_events, color: Color(0xFFF2C466))]),
          Text('Due ${fmt(q.due)} • ${q.tasks.where((t) => t.done).length} of ${q.tasks.length} tasks', style: s1), Pb(q.progress)])),
        Btn('Create quest', () => push(c, CreateQuest(g)))]);
    } else if (tab == 1) {
      body.addAll([
        Card2(child: Row(children: [Icon(Icons.vpn_key_outlined, color: pr), SizedBox(width: 12), Expanded(child: Text('Group code', style: b1)), SelectableText(g.code, style: h1.copyWith(fontSize: 18))])),
        Text('Share this code so friends can join from their own phone.', style: s1), SizedBox(height: 10),
        for (final m in g.members) Card2(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m.id == app.uid ? '${m.name} (you)' : m.name, style: b1),
          Text('${m.role == 'leader' ? 'Leader' : 'Member'} • ${doneBy(g, m.id)} tasks completed', style: s1)]))]);
    } else {
      body.addAll([
        Card2(color: soft, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(g.name, style: h1.copyWith(fontSize: 17)), Text('${g.quests.where((q) => q.complete).length} of ${g.quests.length} quests complete', style: s1),
          Text('$dn of ${all.length} tasks complete • ${all.isEmpty ? 0 : (dn / all.length * 100).round()}%', style: s1), Pb(all.isEmpty ? 0 : dn / all.length)])),
        for (final m in g.members) Card2(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m.name, style: b1),
          Text('${doneBy(g, m.id)} of ${allBy(g, m.id)} assigned tasks', style: s1), Pb(allBy(g, m.id) == 0 ? 0 : doneBy(g, m.id) / allBy(g, m.id))]))]);
    }
    return page(c, 'Group Quests', [
      Card2(child: Row(children: [IconBox(Icon(Icons.group_outlined, color: pr, size: 18)), SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(g.name, style: b1), Text('${g.members.length} members', style: s1)])])),
      Seg(['Quests', 'Members', 'Progress'], tab, (k) => setState(() => tab = k)), ...body],
        action: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(onPressed: () => app.refreshGroups(), icon: Icon(Icons.refresh, color: pr)),
          TextButton(onPressed: () => showDialog(context: c, builder: (d) => AlertDialog(title: Text('Leave ${g.name}?'), actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: Text('Cancel')),
            TextButton(onPressed: () async { Navigator.pop(d); try { await app.leaveGroup(g); if (c.mounted) Navigator.pop(c); } catch (_) { if (c.mounted) snack(c, 'Could not leave the group'); } }, child: Text('Leave'))])), child: Text('Leave', style: s1))]));
  });
}

class CreateQuest extends StatefulWidget {
  final String gid; CreateQuest(Group g, {super.key}) : gid = g.id;
  @override
  State<CreateQuest> createState() => _CreateQuestState();
}
class _CreateQuestState extends State<CreateQuest> {
  final title = TextEditingController(), desc = TextEditingController();
  DateTime start = app.today, due = app.today.add(Duration(days: 7)); int pri = 1;
  @override
  Widget build(BuildContext c) {
    final g = app.group(widget.gid); if (g == null) return gone(c);
    return page(c, 'Create Quest', [
      Container(padding: EdgeInsets.all(14), decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(16)), child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Adventure awaits!', style: b1), Text('Plan a shared goal and grow together.', style: s1)])), Image.asset('assets/pair.png', height: 40)])),
      SizedBox(height: 10),
      Card2(child: Row(children: [Icon(Icons.group_outlined, color: pr), SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Creating a quest for', style: s1), Text(g.name, style: b1)])])),
      lbl('Quest title *'), TextField(controller: title, decoration: dec('e.g. AppDev Presentation')),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [lbl('Start date'), dateTile(c, start, (d) => setState(() => start = d))])), SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [lbl('Due date'), dateTile(c, due, (d) => setState(() => due = d))]))]),
      lbl('Description'), TextField(controller: desc, maxLines: 3, decoration: dec('e.g. Prepare slides presentation')),
      lbl('Priority'), Seg(['Low', 'Medium', 'High'], pri, (k) => setState(() => pri = k)),
      Card2(color: soft, child: Column(children: [Text('Quest completion rewards', style: b1), SizedBox(height: 8),
        Row(children: [Expanded(child: reward('+100 XP', 'Group companion')), SizedBox(width: 10), Expanded(child: reward('+30 coins', 'Your coins'))]), SizedBox(height: 6),
        Text('Rewards unlock after the quest is completed.', style: s1)])),
    ], bottom: Btn('Create quest', () async {
      if (title.text.trim().isEmpty) return snack(c, 'Please enter a quest title');
      try { await app.addQuest(g, title.text.trim(), desc.text.trim(), start, due, pri); if (c.mounted) Navigator.pop(c); }
      catch (_) { if (c.mounted) snack(c, 'Could not create the quest. Check your connection.'); }
    }));
  }
}

class QuestDetails extends StatelessWidget {
  final String gid, qid; QuestDetails(Group g, Quest q, {super.key}) : gid = g.id, qid = q.id;
  @override
  Widget build(BuildContext c) => ListenableBuilder(listenable: app, builder: (_, __) {
    final g = app.group(gid); if (g == null) return gone(c);
    final q = app.questOf(g, qid); if (q == null) return gone(c);
    return page(c, 'Quest Details', [
      Container(padding: EdgeInsets.all(14), decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(18)), child: Row(children: [
        CircleAvatar(backgroundColor: pr, child: Icon(Icons.description_outlined, color: Colors.white)), SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(q.title, style: b1.copyWith(fontSize: 16)), Text('Due: ${fmt(q.due)}', style: s1)]))])),
      SizedBox(height: 14),
      Row(children: [Expanded(child: Text('Progress', style: b1)), Icon(Icons.emoji_events, color: q.complete ? Color(0xFFF2C466) : line)]),
      Text('${q.tasks.where((t) => t.done).length} of ${q.tasks.length} tasks completed', style: s1), Pb(q.progress),
      if (q.desc.isNotEmpty) ...[lbl('Description'), Text(q.desc, style: s1)],
      lbl('Tasks'),
      if (q.tasks.isEmpty) Text('No tasks yet. Assign the first one!', style: s1),
      for (final t in q.tasks) Card2(child: Row(children: [
        check(t.done, () async { final was = q.rewarded; final up = await app.toggleQ(g, q, t); if (!c.mounted) return; if (!was && q.rewarded) snack(c, 'Quest complete! +100 group XP, +30 coins'); if (up) levelUp(c); }), SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.title, style: b1), Text('${t.who == app.uid ? 'You' : g.nameOf(t.who)} • ${t.done ? 'Completed' : 'To do'} • ${rel(t.due)}', style: s1)]))])),
    ], bottom: Btn('Assign task', () => push(c, AssignTask(g, q))));
  });
}

class AssignTask extends StatefulWidget {
  final String gid, qid; AssignTask(Group g, Quest q, {super.key}) : gid = g.id, qid = q.id;
  @override
  State<AssignTask> createState() => _AssignTaskState();
}
class _AssignTaskState extends State<AssignTask> {
  final title = TextEditingController(), desc = TextEditingController();
  String? who; DateTime? due; int pri = 1; bool notify = true;
  @override
  Widget build(BuildContext c) {
    final g = app.group(widget.gid); if (g == null) return gone(c);
    final q = app.questOf(g, widget.qid); if (q == null) return gone(c);
    who ??= g.members.any((m) => m.id == app.uid) ? app.uid : g.members.first.id; due ??= q.due;
    return page(c, 'Assign Task', [
      Container(padding: EdgeInsets.all(12), decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(14)), child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('ASSIGNING TO QUEST', style: s1.copyWith(fontSize: 9)), Text(q.title, style: b1), Text('${g.name} • ${g.members.length} members', style: s1)])), Image.asset('assets/pair.png', height: 40)])),
      lbl('Task title *'), TextField(controller: title, decoration: dec('e.g. Design slides')),
      lbl('Description'), TextField(controller: desc, maxLines: 3, decoration: dec('What needs to be done?')),
      lbl('Assign to *'), DropdownButtonFormField<String>(value: who, decoration: dec(''), items: [for (final m in g.members) DropdownMenuItem(value: m.id, child: Text(m.name))], onChanged: (v) => setState(() => who = v)),
      lbl('Due date *'), dateTile(c, due!, (d) => setState(() => due = d)),
      lbl('Priority'), Seg(['Low', 'Medium', 'High'], pri, (k) => setState(() => pri = k)),
      Card2(color: soft, child: Row(children: [Icon(Icons.star_outline, color: pr), SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Quest rewards', style: b1), Text('Earned upon task completion', style: s1)])), Text('+40 XP', style: b1)])),
      CheckboxListTile(value: notify, onChanged: (v) => setState(() => notify = v!), activeColor: pr, controlAffinity: ListTileControlAffinity.leading, contentPadding: EdgeInsets.zero, title: Text('Notify assigned member', style: s1)),
    ], bottom: Btn('Save assignment', () async {
      if (title.text.trim().isEmpty) return snack(c, 'Please enter a task title');
      try { await app.addQuestTask(q, title.text.trim(), who!, due!, desc.text.trim(), pri); if (c.mounted) Navigator.pop(c); }
      catch (_) { if (c.mounted) snack(c, 'Could not save the task. Check your connection.'); }
    }));
  }
}

const decos = [('Cozy Rug', 0, '🧶'), ('Study Lamp', 80, '💡'), ('Bookshelf', -1, '📚')];
class PetRoom extends StatelessWidget {
  final String gid; PetRoom(Group g, {super.key}) : gid = g.id;
  @override
  Widget build(BuildContext c) => ListenableBuilder(listenable: app, builder: (_, __) {
    final g = app.group(gid); if (g == null) return gone(c);
    return page(c, 'Group Pet Room', [
      Container(height: 190, decoration: BoxDecoration(gradient: LinearGradient(colors: [soft, soft2]), borderRadius: BorderRadius.circular(22)), child: Stack(alignment: Alignment.center, children: [
        Positioned(right: 12, top: 12, child: Container(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Color(0xFFFFF0C4), borderRadius: BorderRadius.circular(99)),
            child: Text('🪙 ${app.coins} coins', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF8A6A10))))),
        Positioned(bottom: 26, child: Container(width: 190, height: 34, decoration: BoxDecoration(color: Color(0xFFA8D3A0), borderRadius: BorderRadius.circular(99)))),
        Positioned(bottom: 34, child: Image.asset(g.pet, height: 120)),
        Positioned(left: 14, bottom: 14, child: Text([for (final d in decos) if (app.owned.contains(d.$1)) d.$3].join(' '), style: TextStyle(fontSize: 26)))])),
      SizedBox(height: 12),
      Card2(child: Column(children: [Row(children: [Expanded(child: Text('${g.petName} • Level ${g.lvl}', style: b1)), Text('${g.xp} / 500 group XP', style: s1)]), Pb(g.xp / 500)])),
      lbl('Decorations ♡'),
      for (final d in decos) Builder(builder: (_) {
        final own = app.owned.contains(d.$1), lockedReq = d.$2 < 0 && app.questsDone < 3;
        final sub2 = own ? 'Placed in room' : d.$2 > 0 ? '${d.$2} coins' : d.$2 == 0 ? 'Free' : 'Finish 3 group quests (${app.questsDone} of 3)';
        return Card2(child: Row(children: [IconBox(Text(d.$3, style: TextStyle(fontSize: 22))), SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(d.$1, style: b1), Text(sub2, style: s1)])),
          if (own) Chip(label: Text('Unlocked', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF2D7A4A))), backgroundColor: Color(0xFFDFF3E6), side: BorderSide.none, padding: EdgeInsets.zero)
          else if (lockedReq) Chip(label: Text('Locked', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)), side: BorderSide.none, padding: EdgeInsets.zero)
          else TextButton(style: TextButton.styleFrom(backgroundColor: pr), onPressed: () {
              final cost = d.$2 < 0 ? 0 : d.$2;
              if (app.coins < cost) return snack(c, 'Not enough coins yet – finish tasks to earn more');
              app.change(() { app.coins -= cost; app.owned.add(d.$1); });
            }, child: Text('Unlock', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)))]));
      }),
    ]);
  });
}

// ───────── Pet & Titles ─────────
class PetPage extends StatelessWidget {
  PetPage({super.key});
  @override
  Widget build(BuildContext c) => page(c, 'My Pet', [
    Container(padding: EdgeInsets.all(20), margin: EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [soft, soft2]), borderRadius: BorderRadius.circular(22)),
        child: Column(children: [Image.asset(app.pet, height: 170), Text('${app.petName} ♡', style: h1.copyWith(fontSize: 26)), Text('Level ${app.lvl}', style: b1.copyWith(fontSize: 16)),
          Pb(app.xp / 500), SizedBox(height: 8), Text('${app.xp} / 500 XP • ${500 - app.xp} XP to Level ${app.lvl + 1}', style: s1.copyWith(fontWeight: FontWeight.w800))])),
    Card2(onTap: () => push(c, TitlesPage()), child: Row(children: [IconBox(Icon(Icons.star_outline, color: pr)), SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Titles', style: b1), Text(app.early >= 3 ? 'The Early Bird' : 'No title yet', style: s1)])), Icon(Icons.chevron_right, color: sub)])),
    Card2(onTap: () => app.groups.isEmpty ? snack(c, 'Join or create a group first') : push(c, PetRoom(app.groups.first)), child: Row(children: [IconBox(Icon(Icons.group_outlined, color: pr)), SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Group Pet Room', style: b1), Text(app.groups.isEmpty ? 'Join a group first' : '${app.groups.first.name} • Level ${app.groups.first.lvl}', style: s1)])), Icon(Icons.chevron_right, color: sub)])),
  ], automaticBack: false);
}

class TitlesPage extends StatefulWidget {
  TitlesPage({super.key});
  @override
  State<TitlesPage> createState() => _TitlesPageState();
}

class _TitlesPageState extends State<TitlesPage> {
  int tab = 0;
  @override
  Widget build(BuildContext c) {
    final all = [
      ('The Early Bird', 'Complete 3 assigned tasks before their deadlines.', app.early, 3),
      ('The Helping Hand', 'Complete 3 tasks assigned to you in group quests.', app.helped, 3),
      ('The Dream Team', 'Complete your first group quest together.', app.questsDone, 1)];
    final l = all.where((t) => tab == 0 || (tab == 1) == (t.$3 >= t.$4));
    return page(c, 'Titles', [
      Text('Earned for your own effort, shown beside your name.', style: s1), SizedBox(height: 10),
      Seg(['All', 'Unlocked', 'Locked'], tab, (k) => setState(() => tab = k)),
      for (final t in l) Card2(child: Row(children: [
        CircleAvatar(backgroundColor: t.$3 >= t.$4 ? Color(0xFFF2C466) : Color(0xFFD9D3E0), child: Icon(t.$3 >= t.$4 ? Icons.star : Icons.lock_outline, color: Colors.white, size: 18)), SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.$1, style: b1), Text(t.$2, style: s1),
          if (t.$3 >= t.$4) Chip(label: Text('Unlocked', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF2D7A4A))), backgroundColor: Color(0xFFDFF3E6), side: BorderSide.none, padding: EdgeInsets.zero)
          else ...[Pb(t.$3 / t.$4), Text('${t.$3} of ${t.$4}', style: s1)]]))]))]);
  }
}

// ───────── Settings ─────────
class SettingsPage extends StatefulWidget {
  SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}
class _SettingsPageState extends State<SettingsPage> {
  late final name = TextEditingController(text: app.user);
  void info(String t, String m, {List<Widget> extra = const []}) => showDialog(context: context, builder: (d) => AlertDialog(title: Text(t), content: Text(m),
      actions: [...extra, TextButton(onPressed: () => Navigator.pop(d), child: Text('OK'))]));
  Widget row(IconData i, String t, String s, VoidCallback f) => Card2(onTap: f, child: Row(children: [Icon(i, color: pr), SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: b1), if (s.isNotEmpty) Text(s, style: s1)])), Icon(Icons.chevron_right, color: sub)]));
  Future<void> out() async { await sb.auth.signOut(); app.reset(); if (mounted) root(context, Splash()); }
  @override
  Widget build(BuildContext c) => page(c, 'Settings', [
    Text('Make Questie yours ♡', style: s1),
    lbl('Display name'), TextField(controller: name, onChanged: (v) { if (v.trim().isNotEmpty) app.change(() => app.user = v.trim()); }, decoration: dec('Name', prefix: Icon(Icons.person_outline, color: pr))),
    lbl('Appearance'),
    Seg(['Light', 'System', 'Dark'], app.mode, (k) { app.change(() => app.mode = k); WidgetsBinding.instance.addPostFrameCallback((_) => rebuildAll()); }),
    row(Icons.settings_outlined, 'Manage account', 'Signed in as ${app.email}', () => info('Manage account', app.email, extra: [TextButton(onPressed: () async {
      try { await sb.rpc('delete_my_account'); await sb.auth.signOut(); app.reset(); if (c.mounted) root(c, Splash()); } catch (_) { if (c.mounted) snack(c, 'Could not delete the account'); }
    }, child: Text('Delete account & data'))])),
    row(Icons.notifications_none, 'Notifications', 'Task reminders, group updates', () => info('Notifications', 'Push reminders are not enabled yet.')),
    row(Icons.shield_outlined, 'Privacy & Security', 'Your data, your control', () => info('Privacy & Security', 'Your data is stored in your Questie account. Group members only see group info, never your personal tasks.')),
    row(Icons.help_outline, 'Help & Support', 'Get help or contact us', () => info('Help & Support', 'Tap a task to edit it, check the circle to complete it and earn XP for your pet.')),
  ], bottom: Btn('Sign out', out));
}