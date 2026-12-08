class PetModel {
  String type;
  String name;
  int level;
  int xp;

  PetModel({
    this.type = 'cat',
    this.name = 'Mochi',
    this.level = 1,
    this.xp = 0,
  });

  String get _kind => type == 'dog' ? 'dog' : 'cat';

  String get _levelSuffix {
    if (level >= 10) return 'lvl10';
    if (level >= 8) return 'lvl8-9';
    if (level >= 6) return 'lvl6-7';
    if (level >= 4) return 'lvl4-5';
    return 'lvl1-3';
  }

  String get idleAsset => 'assets/images/sad${_kind}_$_levelSuffix.png';
  String get happyAsset => 'assets/images/happy${_kind}_$_levelSuffix.png';
  double get xpProgress => (xp / 500).clamp(0.0, 1.0);
  int get xpToNextLevel => 500 - xp;
}