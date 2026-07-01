import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:app9_habit_tracker/core/constants/hive_boxes.dart';
import 'package:app9_habit_tracker/core/utils/date_utils.dart';
import 'package:app9_habit_tracker/data/adapters/hive_adapters.dart';
import 'package:app9_habit_tracker/data/models/habit.dart';
import 'package:app9_habit_tracker/data/repositories/hive_habit_repository.dart';

void main() {
  late Directory tempDir;
  late HiveHabitRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('habit_tracker_test');
    Hive.init(tempDir.path);
    registerHiveAdapters();
    repository = await HiveHabitRepository.open();
  });

  tearDown(() async {
    await Hive.deleteBoxFromDisk(HiveBoxes.habits);
    await Hive.deleteBoxFromDisk(HiveBoxes.completions);
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  Habit sampleHabit({String id = 'habit-1'}) {
    return Habit(
      id: id,
      name: 'Meditate',
      type: HabitType.binary,
      targetCount: 1,
      schedule: ScheduleType.daily,
      colorValue: 0xFF6750A4,
      iconCodePoint: 0xe838,
      createdAt: DateTime(2025, 1, 1),
      sortOrder: 0,
    );
  }

  group('HiveHabitRepository', () {
    test('save and get all habits sorted by sortOrder', () async {
      await repository.saveHabit(sampleHabit(id: 'b').copyWith(sortOrder: 1));
      await repository.saveHabit(sampleHabit(id: 'a').copyWith(sortOrder: 0));

      final habits = await repository.getAllHabits();
      expect(habits.length, 2);
      expect(habits.first.id, 'a');
    });

    test('set and get completion', () async {
      await repository.saveHabit(sampleHabit());
      final today = AppDateUtils.today();

      await repository.setCompletion('habit-1', today, 1);
      final completion = await repository.getCompletion('habit-1', today);
      expect(completion?.count, 1);

      await repository.setCompletion('habit-1', today, 0);
      final cleared = await repository.getCompletion('habit-1', today);
      expect(cleared, isNull);
    });

    test('delete habit removes completions', () async {
      await repository.saveHabit(sampleHabit());
      final today = AppDateUtils.today();
      await repository.setCompletion('habit-1', today, 1);

      await repository.deleteHabit('habit-1');

      expect(await repository.getAllHabits(), isEmpty);
      expect(await repository.getCompletion('habit-1', today), isNull);
    });

    test('getCompletionsInRange', () async {
      await repository.saveHabit(sampleHabit());
      await repository.setCompletion('habit-1', DateTime(2025, 6, 10), 1);
      await repository.setCompletion('habit-1', DateTime(2025, 6, 15), 1);
      await repository.setCompletion('habit-1', DateTime(2025, 6, 20), 1);

      final range = await repository.getCompletionsInRange(
        'habit-1',
        DateTime(2025, 6, 12),
        DateTime(2025, 6, 18),
      );
      expect(range.length, 1);
      expect(range.first.dateKey, '2025-06-15');
    });
  });
}
