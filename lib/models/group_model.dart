import 'quest_model.dart';
import '../services/supabase_service.dart';

class Member {
  final String id;
  final String name;
  final String role;

  Member(this.id, this.name, this.role);
}

class GroupDraft {
  final String name;
  final String desc;
  final String? iconPath;

  GroupDraft(this.name, this.desc, {this.iconPath});
}

class Group {
  String id;
  String name;
  String code;
  String desc;
  String petType;
  String petName;
  int lvl;
  int xp;
  List<Member> members;
  List<Quest> quests;

  Group(
      this.id,
      this.name,
      this.code, {
        this.desc = '',
        this.petType = 'cat',
        this.petName = 'Mochi',
        this.lvl = 1,
        this.xp = 0,
        List<Member>? members,
        List<Quest>? quests,
      })  : members = members ?? [],
        quests = quests ?? [];

  String get _levelSuffix {
    if (lvl >= 10) return 'lvl10';
    if (lvl >= 8) return 'lvl8-9';
    if (lvl >= 6) return 'lvl6-7';
    if (lvl >= 4) return 'lvl4-5';
    return 'lvl1-3';
  }

  DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  bool get isSad {
    final now = _day(DateTime.now());
    return active.any((q) => _day(q.due).isBefore(now));
  }

  String get pet {
    final kind = petType == 'dog' ? 'dog' : 'cat';
    final mood = isSad ? 'sad' : 'happy';
    return 'assets/images/$mood${kind}_$_levelSuffix.png';
  }
  /// Quests that are not archived or deleted (shown on the Active list).
  List<Quest> get liveQuests => quests.where((q) => !q.archived && !q.deleted).toList();

  /// Quests the user has archived (shown on the Archived list).
  List<Quest> get archivedQuests => quests.where((q) => q.archived && !q.deleted).toList();

  /// Quests the user has deleted (shown on the Deleted list).
  List<Quest> get deletedQuests => quests.where((q) => q.deleted).toList();

  List<Quest> get active =>
      quests.where((q) => !q.archived && !q.complete).toList();

  String nameOf(String uid) {
    for (final m in members) {
      if (m.id == uid) return m.name.isEmpty ? 'Member' : m.name;
    }
    return 'Someone';
  }

  void addXp(int n) {
    xp += n;
    while (xp >= 500) {
      xp -= 500;
      lvl++;
    }
  }

  factory Group.fromRow(Map<String, dynamic> m) {
    final gid = m['id'] as String;
    final existingGroup = app.group(gid);
    final existingQuestsMap = {
      for (final q in existingGroup?.quests ?? <Quest>[]) q.id: q
    };

    final mem = [
      for (final x in (m['group_members'] as List? ?? []))
        Member(
          x['user_id'] as String,
          (x['display_name'] as String?) ?? 'Member',
          (x['role'] as String?) ?? 'member',
        )
    ]..sort((a, b) => a.role == 'leader' ? -1 : b.role == 'leader' ? 1 : 0);

    return Group(
      gid,
      m['name'] as String,
      m['code'] as String,
      desc: (m['description'] as String?) ?? '',
      petType: (m['pet_type'] as String?) ?? 'cat',
      petName: (m['pet_name'] as String?) ?? 'Mochi',
      lvl: (m['lvl'] as int?) ?? 1,
      xp: (m['xp'] as int?) ?? 0,
      members: mem,
      quests: [
        for (final q in (m['quests'] as List? ?? []))
          _parseQuest(Map<String, dynamic>.from(q as Map), existingQuestsMap[q['id'] as String?])
      ],
    );
  }

  static Quest _parseQuest(Map<String, dynamic> qMap, Quest? localQuest) {
    final q = Quest.fromRow(qMap);
    if (localQuest != null) {
      if (localQuest.archived) q.archived = true;
      if (localQuest.deleted) q.deleted = true;
    }
    return q;
  }
}