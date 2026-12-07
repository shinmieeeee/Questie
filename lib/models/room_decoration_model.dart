class RoomDecoration {
  final String name;
  final int cost; // 0 = free, -1 = quest milestone unlock
  final String emoji;
  final String imagePath;

  const RoomDecoration(this.name, this.cost, this.emoji, this.imagePath);

  static const List<RoomDecoration> catalog = [
    RoomDecoration('Cozy Rug', 0, '🧶', 'assets/icons/rug.png'),
    RoomDecoration('Study Lamp', 80, '💡', 'assets/icons/lamp.png'),
    RoomDecoration('Bookshelf', -1, '📚', 'assets/icons/bookshelf.png'),
  ];
}