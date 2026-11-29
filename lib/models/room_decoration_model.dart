class RoomDecoration {
  final String name;
  final int cost; // 0 = free, -1 = quest milestone unlock
  final String emoji;

  const RoomDecoration(this.name, this.cost, this.emoji);

  static const List<RoomDecoration> catalog = [
    RoomDecoration('Cozy Rug', 0, '🧶'),
    RoomDecoration('Study Lamp', 80, '💡'),
    RoomDecoration('Bookshelf', -1, '📚'),
  ];
}