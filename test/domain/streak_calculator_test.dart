import 'package:flutter_test/flutter_test.dart';

import 'package:app9_habit_tracker/core/utils/date_utils.dart';
import 'package:app9_habit_tracker/data/models/habit.dart';
import 'package:app9_habit_tracker/data/models/habit_completion.dart';
import 'package:app9_habit_tracker/domain/schedule_evaluator.dart';
import 'package:app9_habit_tracker/domain/streak_calculator.dart';

void main() {
  const scheduleEvaluator = ScheduleEvaluator();
  const streakCalculator = StreakCalculator(scheduleEvaluator);

  Habit habit({
    ScheduleType schedule = ScheduleType.daily,
    List<int> activeDays = const [],
    DateTime? createdAt,
  }) {
    return Habit(
      id: '1',
      name: 'Test',
      type: HabitType.binary,
      targetCount: 1,
      schedule: schedule,
      activeDays: activeDays,
      colorValue: 0xFF6750A4,
      iconCodePoint: 0xe838,
      createdAt: createdAt ?? DateTime(2025, 1, 1),
    );
  }

  group('StreakCalculator', () {
    test('current streak counts consecutive completed scheduled days', () {
      final h = habit();
      final today = DateTime(2025, 6, 18);
      final completions = {
        AppDateUtils.dateKey(today): 1,
        AppDateUtils.dateKey(today.subtract(const Duration(days: 1))): 1,
        AppDateUtils.dateKey(today.subtract(const Duration(days: 2))): 1,
        AppDateUtils.dateKey(today.subtract(const Duration(days: 3))): 0,
      };
      expect(streakCalculator.currentStreak(h, completions, today), 3);
    });

    test('skips non-scheduled days for weekdays habit', () {
      final h = habit(schedule: ScheduleType.weekdays);
      // Wed Jun 18 2025
      final today = DateTime(2025, 6, 18);
      final completions = {
        AppDateUtils.dateKey(today): 1,
        AppDateUtils.dateKey(DateTime(2025, 6, 17)): 1, // Tue
        AppDateUtils.dateKey(DateTime(2025, 6, 16)): 1, // Mon
        // Sat/Sun skipped
        AppDateUtils.dateKey(DateTime(2025, 6, 13)): 1, // Fri
      };
      expect(streakCalculator.currentStreak(h, completions, today), 4);
    });

    test('best streak finds longest run', () {
      final h = habit();
      final today = DateTime(2025, 6, 18);
      final completions = [
        HabitCompletion(habitId: '1', dateKey: '2025-06-10', count: 1),
        HabitCompletion(habitId: '1', dateKey: '2025-06-11', count: 1),
        HabitCompletion(habitId: '1', dateKey: '2025-06-12', count: 1),
        HabitCompletion(habitId: '1', dateKey: '2025-06-14', count: 1),
        HabitCompletion(habitId: '1', dateKey: '2025-06-15', count: 1),
      ];
      expect(streakCalculator.bestStreak(h, completions, today), 3);
    });

    test('completion rate', () {
      final h = habit();
      final start = DateTime(2025, 6, 10);
      final end = DateTime(2025, 6, 14);
      final completions = {
        '2025-06-10': 1,
        '2025-06-11': 1,
        '2025-06-12': 0,
        '2025-06-13': 1,
        '2025-06-14': 0,
      };
      expect(
        streakCalculator.completionRate(h, completions, start, end),
        closeTo(0.6, 0.01),
      );
    });
  });
}
