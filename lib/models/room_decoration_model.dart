class RoomDecoration {
  final String name;
  final int cost; // 0 = free, -1 = quest milestone unlock
  final String emoji;
  final String imagePath;
  final int minLevel; // group level needed before it can be unlocked (0 = none)
  final String? dogImagePath; // optional different image for dog groups

  const RoomDecoration(
      this.name,
      this.cost,
      this.emoji,
      this.imagePath, {
        this.minLevel = 0,
        this.dogImagePath,
      });

  String imageFor(String petType) =>
      (petType == 'dog' && dogImagePath != null) ? dogImagePath! : imagePath;

  static const List<RoomDecoration> catalog = [
    RoomDecoration('Cozy Rug', 0, '🧶', 'assets/icons/rug.png'),
    RoomDecoration('Study Lamp', 80, '💡', 'assets/icons/lamp.png'),
    RoomDecoration('Bookshelf', -1, '📚', 'assets/icons/bookshelf.png'),
    RoomDecoration('Pet Toy', 100, '🧸', 'assets/icons/cat_lvl4-5.png',
        minLevel: 4, dogImagePath: 'assets/icons/dog_lvl4-5.png'),
    RoomDecoration('Pet Bed', 150, '🛏️', 'assets/icons/bed_lvl6-7.png',
        minLevel: 6),
    RoomDecoration('Feeding Station', 200, '🥣',
        'assets/icons/feedingstation_lvl8-9.png',
        minLevel: 8),
    RoomDecoration('Luxury Room', 250, '🏰', 'assets/icons/room_lvl10.jpg',
        minLevel: 10),
  ];
}