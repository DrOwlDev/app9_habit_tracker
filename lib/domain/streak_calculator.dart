import '../core/utils/date_utils.dart';
import '../data/models/habit.dart';
import '../data/models/habit_completion.dart';
import 'schedule_evaluator.dart';

class StreakCalculator {
  const StreakCalculator(this._scheduleEvaluator);

  final ScheduleEvaluator _scheduleEvaluator;

  int currentStreak(
    Habit habit,
    Map<String, int> completionsByDateKey,
    DateTime today,
  ) {
    if (habit.schedule == ScheduleType.timesPerWeek) {
      return _weeklyStreak(habit, completionsByDateKey, today);
    }

    var streak = 0;
    var date = today;

    while (true) {
      if (!_scheduleEvaluator.isScheduledDay(habit, date)) {
        date = date.subtract(const Duration(days: 1));
        if (date.isBefore(habit.createdAt.subtract(const Duration(days: 365)))) {
          break;
        }
        continue;
      }

      final key = AppDateUtils.dateKey(date);
      final count = completionsByDateKey[key] ?? 0;
      if (_scheduleEvaluator.isDayComplete(habit, count)) {
        streak++;
        date = date.subtract(const Duration(days: 1));
      } else if (AppDateUtils.isSameDay(date, today)) {
        // Today not yet complete — check yesterday onward
        date = date.subtract(const Duration(days: 1));
      } else {
        break;
      }

      if (date.isBefore(
        DateTime(habit.createdAt.year, habit.createdAt.month, habit.createdAt.day),
      )) {
        break;
      }
    }

    return streak;
  }

  int bestStreak(
    Habit habit,
    List<HabitCompletion> completions,
    DateTime today,
  ) {
    if (habit.schedule == ScheduleType.timesPerWeek) {
      return _bestWeeklyStreak(habit, completions, today);
    }

    final byKey = {for (final c in completions) c.dateKey: c.count};
    if (byKey.isEmpty) return 0;

    final keys = byKey.keys.toList()..sort();
    final start = AppDateUtils.fromDateKey(keys.first);
    var best = 0;
    var current = 0;
    var date = start;

    while (!date.isAfter(today)) {
      if (_scheduleEvaluator.isScheduledDay(habit, date)) {
        final key = AppDateUtils.dateKey(date);
        final count = byKey[key] ?? 0;
        if (_scheduleEvaluator.isDayComplete(habit, count)) {
          current++;
          if (current > best) best = current;
        } else {
          current = 0;
        }
      }
      date = date.add(const Duration(days: 1));
    }

    return best;
  }

  double completionRate(
    Habit habit,
    Map<String, int> completionsByDateKey,
    DateTime start,
    DateTime end,
  ) {
    var scheduled = 0;
    var completed = 0;
    var date = start;

    while (!date.isAfter(end)) {
      if (_scheduleEvaluator.isScheduledDay(habit, date)) {
        scheduled++;
        final key = AppDateUtils.dateKey(date);
        final count = completionsByDateKey[key] ?? 0;
        if (_scheduleEvaluator.isDayComplete(habit, count)) {
          completed++;
        }
      }
      date = date.add(const Duration(days: 1));
    }

    if (scheduled == 0) return 0;
    return completed / scheduled;
  }

  int _weeklyStreak(
    Habit habit,
    Map<String, int> completionsByDateKey,
    DateTime today,
  ) {
    var streak = 0;
    var weekStart = AppDateUtils.weekStart(today);

    while (true) {
      final progress = _scheduleEvaluator.weekCompletions(
        habit,
        completionsByDateKey,
        weekStart,
      );

      final isCurrentWeek = AppDateUtils.isSameDay(
        weekStart,
        AppDateUtils.weekStart(today),
      );

      if (progress >= habit.timesPerWeek) {
        streak++;
        weekStart = weekStart.subtract(const Duration(days: 7));
      } else if (isCurrentWeek) {
        weekStart = weekStart.subtract(const Duration(days: 7));
      } else {
        break;
      }

      if (weekStart.isBefore(
        AppDateUtils.weekStart(habit.createdAt).subtract(const Duration(days: 7)),
      )) {
        break;
      }
    }

    return streak;
  }

  int _bestWeeklyStreak(
    Habit habit,
    List<HabitCompletion> completions,
    DateTime today,
  ) {
    final byKey = {for (final c in completions) c.dateKey: c.count};
    var best = 0;
    var current = 0;
    var weekStart = AppDateUtils.weekStart(habit.createdAt);
    final lastWeek = AppDateUtils.weekStart(today);

    while (!weekStart.isAfter(lastWeek)) {
      final progress = _scheduleEvaluator.weekCompletions(habit, byKey, weekStart);
      if (progress >= habit.timesPerWeek) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
      weekStart = weekStart.add(const Duration(days: 7));
    }

    return best;
  }
}
