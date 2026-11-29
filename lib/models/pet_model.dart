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

  String get idleAsset => 'assets/images/cat_idle.png';
  String get happyAsset => 'assets/images/happy_cat.png';
  double get xpProgress => (xp / 500).clamp(0.0, 1.0);
  int get xpToNextLevel => 500 - xp;
}