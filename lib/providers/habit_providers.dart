import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/date_utils.dart';
import '../data/models/habit.dart';
import '../data/models/habit_completion.dart';
import '../domain/schedule_evaluator.dart';
import '../domain/streak_calculator.dart';
import '../data/repositories/habit_repository.dart';
import 'repository_providers.dart';

const _scheduleEvaluator = ScheduleEvaluator();
const _streakCalculator = StreakCalculator(_scheduleEvaluator);

class TodayHabitView {
  const TodayHabitView({
    required this.habit,
    required this.todayCount,
    required this.isComplete,
    required this.streak,
    required this.weekProgress,
    required this.weekTarget,
  });

  final Habit habit;
  final int todayCount;
  final bool isComplete;
  final int streak;
  final int weekProgress;
  final int weekTarget;
}

class HabitDetailView {
  const HabitDetailView({
    required this.habit,
    required this.completions,
    required this.currentStreak,
    required this.bestStreak,
    required this.completionRate30,
  });

  final Habit habit;
  final List<HabitCompletion> completions;
  final int currentStreak;
  final int bestStreak;
  final double completionRate30;
}

class HabitStatsView {
  const HabitStatsView({
    required this.overallWeekRate,
    required this.habitRates,
    required this.bestStreaks,
  });

  final double overallWeekRate;
  final List<({Habit habit, double rate})> habitRates;
  final List<({Habit habit, int streak})> bestStreaks;
}

class HabitListState {
  const HabitListState({
    required this.habits,
    required this.completionsByHabit,
    required this.isLoading,
  });

  final List<Habit> habits;
  final Map<String, Map<String, int>> completionsByHabit;
  final bool isLoading;

  HabitListState copyWith({
    List<Habit>? habits,
    Map<String, Map<String, int>>? completionsByHabit,
    bool? isLoading,
  }) {
    return HabitListState(
      habits: habits ?? this.habits,
      completionsByHabit: completionsByHabit ?? this.completionsByHabit,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class HabitListNotifier extends Notifier<HabitListState> {
  @override
  HabitListState build() {
    _load();
    return const HabitListState(
      habits: [],
      completionsByHabit: {},
      isLoading: true,
    );
  }

  HabitRepository get _repo => ref.read(habitRepositoryProvider);

  Future<void> _load() async {
    final habits = await _repo.getAllHabits();
    final completionsByHabit = <String, Map<String, int>>{};
    for (final habit in habits) {
      final completions = await _repo.getAllCompletionsForHabit(habit.id);
      completionsByHabit[habit.id] = {
        for (final c in completions) c.dateKey: c.count,
      };
    }
    state = HabitListState(
      habits: habits,
      completionsByHabit: completionsByHabit,
      isLoading: false,
    );
  }

  Future<void> refresh() => _load();

  Map<String, int> _completionsFor(String habitId) {
    return state.completionsByHabit[habitId] ?? {};
  }

  Future<void> toggleBinary(String habitId) async {
    final today = AppDateUtils.today();
    final current = await _repo.getCompletion(habitId, today);
    final newCount = (current?.count ?? 0) >= 1 ? 0 : 1;
    await _repo.setCompletion(habitId, today, newCount);
    await _load();
  }

  Future<void> incrementCounter(String habitId) async {
    final habit = state.habits.firstWhere((h) => h.id == habitId);
    final today = AppDateUtils.today();
    final current = await _repo.getCompletion(habitId, today);
    final newCount = ((current?.count ?? 0) + 1).clamp(0, habit.targetCount);
    await _repo.setCompletion(habitId, today, newCount);
    await _load();
  }

  Future<void> decrementCounter(String habitId) async {
    final today = AppDateUtils.today();
    final current = await _repo.getCompletion(habitId, today);
    final newCount = ((current?.count ?? 0) - 1).clamp(0, 999);
    await _repo.setCompletion(habitId, today, newCount);
    await _load();
  }

  Future<void> addHabit(Habit habit) async {
    await _repo.saveHabit(habit);
    await _load();
  }

  Future<void> updateHabit(Habit habit) async {
    await _repo.saveHabit(habit);
    await _load();
  }

  Future<void> deleteHabit(String id) async {
    await _repo.deleteHabit(id);
    await _load();
  }

  Future<void> reorderHabits(int oldIndex, int newIndex) async {
    final habits = List<Habit>.from(state.habits);
    if (newIndex > oldIndex) newIndex--;
    final item = habits.removeAt(oldIndex);
    habits.insert(newIndex, item);
    for (var i = 0; i < habits.length; i++) {
      await _repo.saveHabit(habits[i].copyWith(sortOrder: i));
    }
    await _load();
  }

  TodayHabitView todayViewFor(Habit habit) {
    final today = AppDateUtils.today();
    final completions = _completionsFor(habit.id);
    final todayKey = AppDateUtils.dateKey(today);
    final todayCount = completions[todayKey] ?? 0;
    final isComplete = _scheduleEvaluator.isDayComplete(habit, todayCount);
    final streak = _streakCalculator.currentStreak(habit, completions, today);
    final weekProgress = _scheduleEvaluator.weekProgress(habit, completions, today);
    final weekTarget = habit.schedule == ScheduleType.timesPerWeek
        ? habit.timesPerWeek
        : _scheduledDaysThisWeek(habit, today);

    return TodayHabitView(
      habit: habit,
      todayCount: todayCount,
      isComplete: isComplete,
      streak: streak,
      weekProgress: weekProgress,
      weekTarget: weekTarget,
    );
  }

  int _scheduledDaysThisWeek(Habit habit, DateTime today) {
    final weekStart = AppDateUtils.weekStart(today);
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (_scheduleEvaluator.isScheduledDay(
        habit,
        weekStart.add(Duration(days: i)),
      )) {
        count++;
      }
    }
    return count;
  }
}

final habitListNotifierProvider =
    NotifierProvider<HabitListNotifier, HabitListState>(HabitListNotifier.new);

final todayHabitsProvider = Provider<List<TodayHabitView>>((ref) {
  final state = ref.watch(habitListNotifierProvider);
  if (state.isLoading) return [];
  final today = AppDateUtils.today();
  return state.habits
      .where((h) => _scheduleEvaluator.isDueToday(h, today))
      .map((h) => ref.read(habitListNotifierProvider.notifier).todayViewFor(h))
      .toList();
});

final habitDetailProvider =
    FutureProvider.family<HabitDetailView?, String>((ref, habitId) async {
  final state = ref.watch(habitListNotifierProvider);
  final habit = state.habits.where((h) => h.id == habitId).firstOrNull;
  if (habit == null) return null;

  final repo = ref.read(habitRepositoryProvider);
  final completions = await repo.getAllCompletionsForHabit(habitId);
  final byKey = {for (final c in completions) c.dateKey: c.count};
  final today = AppDateUtils.today();

  return HabitDetailView(
    habit: habit,
    completions: completions,
    currentStreak: _streakCalculator.currentStreak(habit, byKey, today),
    bestStreak: _streakCalculator.bestStreak(habit, completions, today),
    completionRate30: _streakCalculator.completionRate(
      habit,
      byKey,
      today.subtract(const Duration(days: 29)),
      today,
    ),
  );
});

final statsProvider = Provider<HabitStatsView>((ref) {
  final state = ref.watch(habitListNotifierProvider);
  final today = AppDateUtils.today();
  final weekStart = AppDateUtils.weekStart(today);

  final habitRates = <({Habit habit, double rate})>[];
  var totalScheduled = 0;
  var totalCompleted = 0;

  for (final habit in state.habits) {
    final completions = state.completionsByHabit[habit.id] ?? {};
    final rate = _streakCalculator.completionRate(
      habit,
      completions,
      weekStart,
      today,
    );
    habitRates.add((habit: habit, rate: rate));

    var date = weekStart;
    while (!date.isAfter(today)) {
      if (_scheduleEvaluator.isScheduledDay(habit, date)) {
        totalScheduled++;
        final key = AppDateUtils.dateKey(date);
        if (_scheduleEvaluator.isDayComplete(habit, completions[key] ?? 0)) {
          totalCompleted++;
        }
      }
      date = date.add(const Duration(days: 1));
    }
  }

  final bestStreaks = state.habits.map((habit) {
    final completions = state.completionsByHabit[habit.id] ?? {};
    return (
      habit: habit,
      streak: _streakCalculator.currentStreak(habit, completions, today),
    );
  }).toList()
    ..sort((a, b) => b.streak.compareTo(a.streak));

  final overallWeekRate =
      totalScheduled == 0 ? 0.0 : totalCompleted / totalScheduled;

  return HabitStatsView(
    overallWeekRate: overallWeekRate,
    habitRates: habitRates,
    bestStreaks: bestStreaks,
  );
});

const _uuid = Uuid();

Habit createDefaultHabit({String? name}) {
  return Habit(
    id: _uuid.v4(),
    name: name ?? '',
    type: HabitType.binary,
    targetCount: 1,
    schedule: ScheduleType.daily,
    colorValue: 0xFF009688,
    iconCodePoint: 0xe86c,
    createdAt: DateTime.now(),
    sortOrder: 0,
  );
}
