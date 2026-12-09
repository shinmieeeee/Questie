import 'package:shared_preferences/shared_preferences.dart';
import '../models/group_model.dart';
import '../models/quest_model.dart';
import '../theme/app_theme.dart';
import 'pet_service.dart';
import 'supabase_service.dart';

class GroupService {
  static Future<Group?> createGroup(
      String name,
      String desc,
      String petType,
      String petName,
      ) async {
    final id = await sb.rpc('create_group', params: {
      'p_name': name,
      'p_desc': desc,
      'p_pet_type': petType,
      'p_pet_name': petName,
    });
    await app.refreshGroups();
    return app.group(id as String);
  }

  static Future<Group?> joinGroup(String code) async {
    final id = await sb.rpc('join_group', params: {'p_code': code});
    await app.refreshGroups();
    return app.group(id as String);
  }

  static Future<void> leaveGroup(Group g) async {
    await sb
        .from('group_members')
        .delete()
        .eq('group_id', g.id)
        .eq('user_id', app.uid);
    app.groups.removeWhere((x) => x.id == g.id);
    app.notifyListeners();
  }

  static Future<void> addQuest(
      Group g,
      String title,
      String desc,
      DateTime start,
      DateTime due,
      int pri,
      ) async {
    await sb.from('quests').insert({
      'group_id': g.id,
      'title': title,
      'description': desc,
      'start_date': ds(start),
      'due_date': ds(due),
      'priority': pri,
    });
    await app.refreshGroups();
  }

  static Future<void> addQuestTask(
      Quest q,
      String title,
      String who,
      DateTime due,
      String desc,
      int pri,
      ) async {
    await sb.from('quest_tasks').insert({
      'quest_id': q.id,
      'title': title,
      'description': desc,
      'assigned_to': who,
      'due_date': ds(due),
      'priority': pri,
    });
    await app.refreshGroups();
  }

  static Future<bool> toggleQuestTask(Group g, Quest q, QuestTask t) async {
    t.done = !t.done;
    var levelledUp = false;
    var questRewarded = false;
    var addGroupXp = 0;

    if (t.done && !t.paid) {
      t.paid = true;
      addGroupXp += 40;
      if (t.who == app.uid) {
        app.helped++;
        levelledUp = PetService.gainXp(40);
      }
    }
    if (q.complete && !q.rewarded) {
      q.rewarded = true;
      addGroupXp += 100;
      app.coins += 30;
      questRewarded = true;
    }
    g.addXp(addGroupXp);
    app.notifyListeners();

    try {
      await sb
          .from('quest_tasks')
          .update({'done': t.done, 'paid': t.paid}).eq('id', t.id);
      if (questRewarded) {
        await sb.from('quests').update({'rewarded': true}).eq('id', q.id);
      }
      if (addGroupXp > 0) {
        await sb.rpc('add_group_xp', params: {'p_group': g.id, 'p_amount': addGroupXp});
      }
    } catch (_) {}
    return levelledUp;
  }

  static Future<void> _saveQuestFlags(Group g) async {
    try {
      final p = await SharedPreferences.getInstance();
      final archivedIds = g.quests.where((q) => q.archived).map((q) => q.id).toList();
      final deletedIds = g.quests.where((q) => q.deleted).map((q) => q.id).toList();
      await p.setStringList('archived_quests_${g.id}', archivedIds);
      await p.setStringList('deleted_quests_${g.id}', deletedIds);
    } catch (_) {}
  }

  static Future<void> loadQuestFlags(Group g) async {
    try {
      final p = await SharedPreferences.getInstance();
      final archivedIds = p.getStringList('archived_quests_${g.id}') ?? [];
      final deletedIds = p.getStringList('deleted_quests_${g.id}') ?? [];
      for (final q in g.quests) {
        if (archivedIds.contains(q.id)) q.archived = true;
        if (deletedIds.contains(q.id)) q.deleted = true;
      }
    } catch (_) {}
  }

  static Future<void> archiveQuest(Group g, Quest q) async {
    q.archived = true;
    q.deleted = false;
    app.notifyListeners();
    await _saveQuestFlags(g);
    try {
      await sb.from('quests').update({'archived': true, 'deleted': false}).eq('id', q.id);
    } catch (_) {}
  }

  static Future<void> unarchiveQuest(Group g, Quest q) async {
    q.archived = false;
    app.notifyListeners();
    await _saveQuestFlags(g);
    try {
      await sb.from('quests').update({'archived': false}).eq('id', q.id);
    } catch (_) {}
  }

  static Future<void> deleteQuest(Group g, Quest q) async {
    q.deleted = true;
    q.archived = false;
    app.notifyListeners();
    await _saveQuestFlags(g);
    try {
      await sb.from('quests').update({'deleted': true, 'archived': false}).eq('id', q.id);
    } catch (_) {}
  }

  static Future<void> restoreQuest(Group g, Quest q) async {
    q.deleted = false;
    q.archived = false;
    app.notifyListeners();
    await _saveQuestFlags(g);
    try {
      await sb.from('quests').update({'deleted': false, 'archived': false}).eq('id', q.id);
    } catch (_) {}
  }

  static Future<void> permanentDeleteQuest(Group g, Quest q) async {
    g.quests.removeWhere((x) => x.id == q.id);
    app.notifyListeners();
    await _saveQuestFlags(g);
    try {
      await sb.from('quest_tasks').delete().eq('quest_id', q.id);
      await sb.from('quests').delete().eq('id', q.id);
    } catch (_) {}
  }
}
