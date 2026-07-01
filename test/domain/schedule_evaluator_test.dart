import 'package:flutter_test/flutter_test.dart';

import 'package:app9_habit_tracker/core/utils/date_utils.dart';
import 'package:app9_habit_tracker/data/models/habit.dart';
import 'package:app9_habit_tracker/domain/schedule_evaluator.dart';

void main() {
  const evaluator = ScheduleEvaluator();

  Habit habit({
    ScheduleType schedule = ScheduleType.daily,
    List<int> activeDays = const [],
    int timesPerWeek = 3,
    HabitType type = HabitType.binary,
    int targetCount = 1,
  }) {
    return Habit(
      id: '1',
      name: 'Test',
      type: type,
      targetCount: targetCount,
      schedule: schedule,
      activeDays: activeDays,
      timesPerWeek: timesPerWeek,
      colorValue: 0xFF6750A4,
      iconCodePoint: 0xe838,
      createdAt: DateTime(2025, 1, 1),
    );
  }

  group('ScheduleEvaluator', () {
    test('daily is always scheduled', () {
      expect(evaluator.isScheduledDay(habit(), DateTime(2025, 6, 15)), isTrue);
    });

    test('weekdays only Mon-Fri', () {
      final h = habit(schedule: ScheduleType.weekdays);
      expect(evaluator.isScheduledDay(h, DateTime(2025, 6, 16)), isTrue); // Mon
      expect(evaluator.isScheduledDay(h, DateTime(2025, 6, 21)), isFalse); // Sat
    });

    test('specific days', () {
      final h = habit(
        schedule: ScheduleType.specificDays,
        activeDays: [0, 2, 4], // Mon, Wed, Fri
      );
      expect(evaluator.isScheduledDay(h, DateTime(2025, 6, 16)), isTrue); // Mon
      expect(evaluator.isScheduledDay(h, DateTime(2025, 6, 17)), isFalse); // Tue
    });

    test('times per week is always shown', () {
      final h = habit(schedule: ScheduleType.timesPerWeek);
      expect(evaluator.isScheduledDay(h, DateTime(2025, 6, 21)), isTrue);
    });

    test('isDayComplete for binary and counter', () {
      expect(evaluator.isDayComplete(habit(), 1), isTrue);
      expect(evaluator.isDayComplete(habit(), 0), isFalse);
      expect(
        evaluator.isDayComplete(
          habit(type: HabitType.counter, targetCount: 8),
          8,
        ),
        isTrue,
      );
      expect(
        evaluator.isDayComplete(
          habit(type: HabitType.counter, targetCount: 8),
          5,
        ),
        isFalse,
      );
    });

    test('weekCompletions counts completed days in week', () {
      final h = habit();
      final weekStart = AppDateUtils.weekStart(DateTime(2025, 6, 18));
      final completions = {
        AppDateUtils.dateKey(weekStart): 1,
        AppDateUtils.dateKey(weekStart.add(const Duration(days: 1))): 1,
        AppDateUtils.dateKey(weekStart.add(const Duration(days: 2))): 0,
      };
      expect(evaluator.weekCompletions(h, completions, weekStart), 2);
    });
  });
}
