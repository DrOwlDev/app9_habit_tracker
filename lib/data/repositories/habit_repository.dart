import '../models/habit.dart';
import '../models/habit_completion.dart';

abstract class HabitRepository {
  Future<List<Habit>> getAllHabits();

  Future<void> saveHabit(Habit habit);

  Future<void> deleteHabit(String id);

  Future<HabitCompletion?> getCompletion(String habitId, DateTime date);

  Future<void> setCompletion(String habitId, DateTime date, int count);

  Future<List<HabitCompletion>> getCompletionsInRange(
    String habitId,
    DateTime start,
    DateTime end,
  );

  Future<List<HabitCompletion>> getAllCompletionsForHabit(String habitId);

  Stream<void> watchChanges();
}
