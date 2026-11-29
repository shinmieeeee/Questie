import 'package:flutter/material.dart';
import '../../models/title_achievement_model.dart';
import '../../services/supabase_service.dart';

class TitlesController extends ChangeNotifier {
  int selectedTab = 0;

  void setTab(int index) {
    selectedTab = index;
    notifyListeners();
  }

  List<TitleAchievement> get allTitles => [
    TitleAchievement(
      title: 'The Early Bird',
      description: 'Complete 3 assigned tasks before their deadlines.',
      current: app.early,
      target: 3,
    ),
    TitleAchievement(
      title: 'The Helping Hand',
      description: 'Complete 3 tasks assigned to you in group quests.',
      current: app.helped,
      target: 3,
    ),
    TitleAchievement(
      title: 'The Dream Team',
      description: 'Complete your first group quest together.',
      current: app.questsDone,
      target: 1,
    ),
  ];

  List<TitleAchievement> get filteredTitles => allTitles
      .where((t) => selectedTab == 0 || (selectedTab == 1) == t.isUnlocked)
      .toList();

  String get bannerLabel {
    if (selectedTab == 0) {
      return app.early >= 3 ? 'The Early Bird' : 'All Titles';
    }
    return selectedTab == 1 ? 'Unlocked Titles' : 'Locked Titles';
  }
}