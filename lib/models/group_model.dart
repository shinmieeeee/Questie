import 'quest_model.dart';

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

  String get pet => petType == 'dog'
      ? 'assets/images/happy_dog.png'
      : 'assets/images/happy_cat.png';
  List<Quest> get active => quests.where((q) => !q.complete).toList();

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
    final mem = [
      for (final x in (m['group_members'] as List? ?? []))
        Member(
          x['user_id'] as String,
          (x['display_name'] as String?) ?? 'Member',
          (x['role'] as String?) ?? 'member',
        )
    ]..sort((a, b) => a.role == 'leader' ? -1 : b.role == 'leader' ? 1 : 0);

    return Group(
      m['id'] as String,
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
          Quest.fromRow(Map<String, dynamic>.from(q as Map))
      ],
    );
  }
}