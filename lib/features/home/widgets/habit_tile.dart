import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/icon_utils.dart';
import '../../../data/models/habit.dart';
import '../../../providers/habit_providers.dart';

class HabitTile extends ConsumerWidget {
  const HabitTile({super.key, required this.view});

  final TodayHabitView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = view.habit;
    final color = Color(habit.colorValue);
    final notifier = ref.read(habitListNotifierProvider.notifier);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: view.isComplete
            ? color.withValues(alpha: 0.12)
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: view.isComplete
            ? Border.all(color: color.withValues(alpha: 0.4))
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (habit.type == HabitType.binary) {
              HapticFeedback.lightImpact();
              notifier.toggleBinary(habit.id);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    habitIcon(habit.iconCodePoint),
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              decoration: view.isComplete
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                      const SizedBox(height: 4),
                      _Subtitle(view: view),
                    ],
                  ),
                ),
                if (view.streak > 0) ...[
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('🔥 ${view.streak}'),
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(width: 8),
                ],
                _ActionWidget(
                  view: view,
                  color: color,
                  onToggle: () {
                    HapticFeedback.lightImpact();
                    notifier.toggleBinary(habit.id);
                  },
                  onIncrement: () {
                    HapticFeedback.lightImpact();
                    notifier.incrementCounter(habit.id);
                  },
                  onDecrement: () {
                    HapticFeedback.selectionClick();
                    notifier.decrementCounter(habit.id);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.view});

  final TodayHabitView view;

  @override
  Widget build(BuildContext context) {
    if (view.habit.schedule == ScheduleType.timesPerWeek) {
      return Text(
        '${view.weekProgress}/${view.weekTarget} this week',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      );
    }

    if (view.habit.type == HabitType.counter) {
      return Text(
        '${view.todayCount}/${view.habit.targetCount} today',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      );
    }

    return Text(
      view.isComplete ? 'Completed' : 'Tap to complete',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }
}

class _ActionWidget extends StatelessWidget {
  const _ActionWidget({
    required this.view,
    required this.color,
    required this.onToggle,
    required this.onIncrement,
    required this.onDecrement,
  });

  final TodayHabitView view;
  final Color color;
  final VoidCallback onToggle;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    if (view.habit.type == HabitType.counter) {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onDecrement,
              icon: const Icon(Icons.remove),
              visualDensity: VisualDensity.compact,
            ),
            SizedBox(
              width: 36,
              height: 36,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: view.habit.targetCount == 0
                        ? 0
                        : view.todayCount / view.habit.targetCount,
                    strokeWidth: 3,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.2),
                  ),
                  Text(
                    '${view.todayCount}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onIncrement,
              icon: const Icon(Icons.add),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      );
    }

    return Checkbox(
      value: view.isComplete,
      onChanged: (_) => onToggle(),
      activeColor: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    );
  }
}
