class TitleAchievement {
  final String title;
  final String description;
  final int current;
  final int target;

  const TitleAchievement({
    required this.title,
    required this.description,
    required this.current,
    required this.target,
  });

  bool get isUnlocked => current >= target;
  double get progress => target == 0 ? 0 : (current / target).clamp(0.0, 1.0);
}