class HabitCompletion {
  const HabitCompletion({
    required this.habitId,
    required this.dateKey,
    required this.count,
  });

  final String habitId;
  final String dateKey;
  final int count;

  String get storageKey => '$habitId|$dateKey';

  HabitCompletion copyWith({
    String? habitId,
    String? dateKey,
    int? count,
  }) {
    return HabitCompletion(
      habitId: habitId ?? this.habitId,
      dateKey: dateKey ?? this.dateKey,
      count: count ?? this.count,
    );
  }
}
