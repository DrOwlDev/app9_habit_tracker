import 'dart:async';

import 'package:hive/hive.dart';

import '../../core/constants/hive_boxes.dart';
import '../../core/utils/date_utils.dart';
import '../models/habit.dart';
import '../models/habit_completion.dart';
import 'habit_repository.dart';

class HiveHabitRepository implements HabitRepository {
  HiveHabitRepository({
    required Box<Habit> habitsBox,
    required Box<HabitCompletion> completionsBox,
  })  : _habitsBox = habitsBox,
        _completionsBox = completionsBox;

  final Box<Habit> _habitsBox;
  final Box<HabitCompletion> _completionsBox;
  final _changesController = StreamController<void>.broadcast();

  @override
  Future<List<Habit>> getAllHabits() async {
    final habits = _habitsBox.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return habits;
  }

  @override
  Future<void> saveHabit(Habit habit) async {
    await _habitsBox.put(habit.id, habit);
    _notify();
  }

  @override
  Future<void> deleteHabit(String id) async {
    await _habitsBox.delete(id);
    final keysToDelete = _completionsBox.keys
        .where((key) => key.toString().startsWith('$id|'))
        .toList();
    await _completionsBox.deleteAll(keysToDelete);
    _notify();
  }

  @override
  Future<HabitCompletion?> getCompletion(String habitId, DateTime date) async {
    final key = _completionKey(habitId, date);
    return _completionsBox.get(key);
  }

  @override
  Future<void> setCompletion(String habitId, DateTime date, int count) async {
    final key = _completionKey(habitId, date);
    if (count <= 0) {
      await _completionsBox.delete(key);
    } else {
      await _completionsBox.put(
        key,
        HabitCompletion(
          habitId: habitId,
          dateKey: AppDateUtils.dateKey(date),
          count: count,
        ),
      );
    }
    _notify();
  }

  @override
  Future<List<HabitCompletion>> getCompletionsInRange(
    String habitId,
    DateTime start,
    DateTime end,
  ) async {
    final startKey = AppDateUtils.dateKey(start);
    final endKey = AppDateUtils.dateKey(end);
    return _completionsBox.values
        .where(
          (c) =>
              c.habitId == habitId &&
              c.dateKey.compareTo(startKey) >= 0 &&
              c.dateKey.compareTo(endKey) <= 0,
        )
        .toList();
  }

  @override
  Future<List<HabitCompletion>> getAllCompletionsForHabit(String habitId) async {
    return _completionsBox.values.where((c) => c.habitId == habitId).toList();
  }

  @override
  Stream<void> watchChanges() => _changesController.stream;

  String _completionKey(String habitId, DateTime date) {
    return '$habitId|${AppDateUtils.dateKey(date)}';
  }

  void _notify() {
    if (!_changesController.isClosed) {
      _changesController.add(null);
    }
  }

  static Future<HiveHabitRepository> open() async {
    final habitsBox = await Hive.openBox<Habit>(HiveBoxes.habits);
    final completionsBox = await Hive.openBox<HabitCompletion>(HiveBoxes.completions);
    return HiveHabitRepository(
      habitsBox: habitsBox,
      completionsBox: completionsBox,
    );
  }
}
