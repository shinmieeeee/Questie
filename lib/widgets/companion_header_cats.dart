import 'package:flutter/material.dart';
import '../models/group_model.dart';
import '../models/task_model.dart';
import '../screens/level_up/level_up_screen.dart';
import '../services/task_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class CompanionHeaderCats extends StatelessWidget {
  final double height;
  const CompanionHeaderCats({super.key, this.height = 56});

  @override
  Widget build(BuildContext context) => Image.asset('assets/icons/pair.png', height: height);
}

class Card2 extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;

  const Card2({super.key, required this.child, this.onTap, this.color});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color ?? card,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    ),
  );
}

class IconBox extends StatelessWidget {
  final Widget child;
  final Color? bg2;

  const IconBox(this.child, {super.key, this.bg2});

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: bg2 ?? soft,
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}

Widget page(
    BuildContext c,
    String title,
    List<Widget> kids, {
      Widget? action,
      Widget? bottom,
      Widget? fab,
      bool automaticBack = true,
    }) =>
    Scaffold(
      backgroundColor: bg,
      floatingActionButton: fab,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        leading: automaticBack && Navigator.canPop(c)
            ? const BackButton(color: pr)
            : null,
        title: Text(title, style: h1),
        actions: [?action, const SizedBox(width: 8)],      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
        children: kids,
      ),
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
          child: bottom,
        ),
      ),
    );

void push(BuildContext c, Widget w) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => w));

void root(BuildContext c, Widget w) => Navigator.pushAndRemoveUntil(
    c, MaterialPageRoute(builder: (_) => w), (_) => false);

void snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

Widget check(bool on, VoidCallback f) => GestureDetector(
  onTap: f,
  child: Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? pr : null,
      border: Border.all(color: on ? pr : line, width: 2),
    ),
    child: on
        ? const Icon(Icons.check, size: 14, color: Colors.white)
        : null,
  ),
);

Widget dateTile(BuildContext c, DateTime d, ValueChanged<DateTime> f) => Card2(
  onTap: () async {
    final x = await showDatePicker(
      context: c,
      initialDate: d,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (x != null) f(day(x));
  },
  child: Row(
    children: [
      const Icon(Icons.calendar_today_outlined, color: pr, size: 18),
      const SizedBox(width: 10),
      Text(fmt(d), style: b1),
    ],
  ),
);

Widget reward(String a, String b) => Container(
  padding: const EdgeInsets.all(10),
  decoration: BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(12),
  ),
  child: Column(
    children: [Text(a, style: b1), Text(b, style: s1)],
  ),
);

int doneBy(Group g, String id) =>
    g.quests.expand((q) => q.tasks).where((t) => t.who == id && t.done).length;

int allBy(Group g, String id) =>
    g.quests.expand((q) => q.tasks).where((t) => t.who == id).length;

Widget gone(BuildContext c) => page(c, 'Group', [
  const SizedBox(height: 30),
  Center(child: Text('This group is no longer available.', style: s1)),
]);

void toggleTask(BuildContext c, Task t) {
  if (TaskService.toggleTask(t)) showLevelUpDialog(c);
}