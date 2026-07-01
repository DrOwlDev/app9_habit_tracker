import '../core/utils/date_utils.dart';
import '../data/models/habit.dart';

class ScheduleEvaluator {
  const ScheduleEvaluator();

  bool isScheduledDay(Habit habit, DateTime date) {
    switch (habit.schedule) {
      case ScheduleType.daily:
      case ScheduleType.timesPerWeek:
        return true;
      case ScheduleType.weekdays:
        return date.weekday >= DateTime.monday && date.weekday <= DateTime.friday;
      case ScheduleType.specificDays:
        return habit.activeDays.contains(AppDateUtils.weekdayIndex(date));
    }
  }

  bool isDueToday(Habit habit, DateTime today) {
    return isScheduledDay(habit, today);
  }

  bool isDayComplete(Habit habit, int count) {
    if (habit.type == HabitType.binary) {
      return count >= 1;
    }
    return count >= habit.targetCount;
  }

  int weekCompletions(
    Habit habit,
    Map<String, int> completionsByDateKey,
    DateTime weekStart,
  ) {
    var total = 0;
    for (var i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final key = AppDateUtils.dateKey(day);
      final count = completionsByDateKey[key] ?? 0;
      if (isDayComplete(habit, count)) {
        total++;
      }
    }
    return total;
  }

  int weekProgress(
    Habit habit,
    Map<String, int> completionsByDateKey,
    DateTime referenceDate,
  ) {
    final start = AppDateUtils.weekStart(referenceDate);
    return weekCompletions(habit, completionsByDateKey, start);
  }

  String scheduleLabel(Habit habit) {
    switch (habit.schedule) {
      case ScheduleType.daily:
        return 'Daily';
      case ScheduleType.weekdays:
        return 'Weekdays';
      case ScheduleType.specificDays:
        const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final days = habit.activeDays.map((d) => dayNames[d]).join(', ');
        return days.isEmpty ? 'No days selected' : days;
      case ScheduleType.timesPerWeek:
        return '${habit.timesPerWeek}x per week';
    }
  }
}
