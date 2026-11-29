import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../screens/my_groups/my_groups_screen.dart';
import '../screens/my_pet/my_pet_screen.dart';
import '../screens/tasks/tasks_screen.dart';
import '../services/supabase_service.dart';
import '../theme/app_colors.dart';

class QuestieBottomNav extends StatefulWidget {
  const QuestieBottomNav({super.key});

  @override
  State<QuestieBottomNav> createState() => _QuestieBottomNavState();
}

class _QuestieBottomNavState extends State<QuestieBottomNav> {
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
        builder: (_, _) => IndexedStack(
          index: i,
          children: const [
            HomeScreen(),
            TasksScreen(),
            MyGroupsScreen(),
            MyPetScreen(),
          ],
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