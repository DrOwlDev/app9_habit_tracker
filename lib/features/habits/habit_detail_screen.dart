import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_utils.dart';
import '../../data/models/habit.dart';
import '../../data/models/habit_completion.dart';
import '../../domain/schedule_evaluator.dart';
import '../../providers/habit_providers.dart';
import '../stats/widgets/weekly_heatmap.dart';
import 'habit_form_screen.dart';

const _scheduleEvaluator = ScheduleEvaluator();

class HabitDetailScreen extends ConsumerWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(habitDetailProvider(habitId));

    return detailAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error: $e')),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Habit not found')),
          );
        }

        final habit = detail.habit;
        final color = Color(habit.colorValue);

        return Scaffold(
          appBar: AppBar(
            title: Text(habit.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => HabitFormScreen(habit: habit),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, ref, habit),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  _StatCard(
                    label: 'Current streak',
                    value: '${detail.currentStreak}',
                    icon: Icons.local_fire_department,
                    color: color,
                  ),
                  const SizedBox(width: 8),
                  _StatCard(
                    label: 'Best streak',
                    value: '${detail.bestStreak}',
                    icon: Icons.emoji_events_outlined,
                    color: color,
                  ),
                  const SizedBox(width: 8),
                  _StatCard(
                    label: '30-day rate',
                    value: '${(detail.completionRate30 * 100).round()}%',
                    icon: Icons.trending_up,
                    color: color,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Activity',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              WeeklyHeatmap(
                habit: habit,
                completions: detail.completions,
                weeks: 12,
              ),
              const SizedBox(height: 20),
              Text(
                'Recent history',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ..._recentHistory(habit, detail.completions).map(
                (entry) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    entry.complete ? Icons.check_circle : Icons.circle_outlined,
                    color: entry.complete ? color : null,
                  ),
                  title: Text(AppDateUtils.formatShortDate(entry.date)),
                  trailing: Text(entry.label),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('Delete "${habit.name}" and all its history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(habitListNotifierProvider.notifier).deleteHabit(habit.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  List<_HistoryEntry> _recentHistory(
    Habit habit,
    List<HabitCompletion> completions,
  ) {
    final byKey = {for (final c in completions) c.dateKey: c.count};
    final today = AppDateUtils.today();
    final entries = <_HistoryEntry>[];

    for (var i = 0; i < 14; i++) {
      final date = today.subtract(Duration(days: i));
      if (!_scheduleEvaluator.isScheduledDay(habit, date)) continue;

      final key = AppDateUtils.dateKey(date);
      final count = byKey[key] ?? 0;
      final complete = _scheduleEvaluator.isDayComplete(habit, count);
      entries.add(
        _HistoryEntry(
          date: date,
          complete: complete,
          label: habit.type == HabitType.counter
              ? '$count/${habit.targetCount}'
              : complete
                  ? 'Done'
                  : 'Missed',
        ),
      );
    }

    return entries;
  }
}

class _HistoryEntry {
  const _HistoryEntry({
    required this.date,
    required this.complete,
    required this.label,
  });

  final DateTime date;
  final bool complete;
  final String label;
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
