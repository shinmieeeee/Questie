import 'supabase_service.dart';

class PetService {
  static bool gainXp(int amount) {
    app.coins += 10;
    app.xp += amount;
    if (app.xp >= 500) {
      app.xp -= 500;
      app.lvl++;
      return true;
    }
    return false;
  }

  static void unlockDecoration(String name, int cost) {
    app.change(() {
      app.coins -= cost;
      app.owned.add(name);
      if (!app.equipped.contains(name)) {
        app.equipped.add(name);
      }
    });
  }

  static void equipDecoration(String name) {
    app.change(() {
      if (app.owned.contains(name) && !app.equipped.contains(name)) {
        app.equipped.add(name);
      }
    });
  }

  static void unequipDecoration(String name) {
    app.change(() {
      if (app.equipped.contains(name)) {
        app.equipped.remove(name);
      }
    });
  }
}