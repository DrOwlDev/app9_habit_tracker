enum HabitType { binary, counter }

enum ScheduleType { daily, weekdays, specificDays, timesPerWeek }

class Habit {
  const Habit({
    required this.id,
    required this.name,
    this.description,
    required this.type,
    required this.targetCount,
    required this.schedule,
    this.activeDays = const [],
    this.timesPerWeek = 3,
    required this.colorValue,
    required this.iconCodePoint,
    required this.createdAt,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final String? description;
  final HabitType type;
  final int targetCount;
  final ScheduleType schedule;
  final List<int> activeDays;
  final int timesPerWeek;
  final int colorValue;
  final int iconCodePoint;
  final DateTime createdAt;
  final int sortOrder;

  Habit copyWith({
    String? id,
    String? name,
    String? description,
    HabitType? type,
    int? targetCount,
    ScheduleType? schedule,
    List<int>? activeDays,
    int? timesPerWeek,
    int? colorValue,
    int? iconCodePoint,
    DateTime? createdAt,
    int? sortOrder,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      targetCount: targetCount ?? this.targetCount,
      schedule: schedule ?? this.schedule,
      activeDays: activeDays ?? List<int>.from(this.activeDays),
      timesPerWeek: timesPerWeek ?? this.timesPerWeek,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      createdAt: createdAt ?? this.createdAt,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
