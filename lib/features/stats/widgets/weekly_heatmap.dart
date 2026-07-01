import 'package:flutter/material.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/models/habit.dart';
import '../../../data/models/habit_completion.dart';
import '../../../domain/schedule_evaluator.dart';

const _scheduleEvaluator = ScheduleEvaluator();

class WeeklyHeatmap extends StatelessWidget {
  const WeeklyHeatmap({
    super.key,
    required this.habit,
    required this.completions,
    this.weeks = 12,
  });

  final Habit habit;
  final List<HabitCompletion> completions;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.colorValue);
    final byKey = {for (final c in completions) c.dateKey: c.count};
    final today = AppDateUtils.today();
    final currentWeekStart = AppDateUtils.weekStart(today);
    final startWeek =
        currentWeekStart.subtract(Duration(days: (weeks - 1) * 7));

    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: dayLabels
                  .map(
                    (d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 4),
            ...List.generate(weeks, (weekIndex) {
              final weekStart = startWeek.add(Duration(days: weekIndex * 7));
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: List.generate(7, (dayIndex) {
                    final date = weekStart.add(Duration(days: dayIndex));
                    if (date.isAfter(today)) {
                      return Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Container(
                            margin: const EdgeInsets.all(1.5),
                          ),
                        ),
                      );
                    }

                    final scheduled =
                        _scheduleEvaluator.isScheduledDay(habit, date);
                    final key = AppDateUtils.dateKey(date);
                    final count = byKey[key] ?? 0;
                    final complete =
                        scheduled && _scheduleEvaluator.isDayComplete(habit, count);
                    final partial = scheduled &&
                        count > 0 &&
                        !_scheduleEvaluator.isDayComplete(habit, count);

                    Color cellColor;
                    if (!scheduled) {
                      cellColor = Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.3);
                    } else if (complete) {
                      cellColor = color;
                    } else if (partial) {
                      cellColor = color.withValues(alpha: 0.4);
                    } else {
                      cellColor = Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest;
                    }

                    return Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          margin: const EdgeInsets.all(1.5),
                          decoration: BoxDecoration(
                            color: cellColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
