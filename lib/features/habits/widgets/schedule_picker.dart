import 'package:flutter/material.dart';

import '../../../data/models/habit.dart';

class SchedulePicker extends StatelessWidget {
  const SchedulePicker({
    super.key,
    required this.schedule,
    required this.activeDays,
    required this.timesPerWeek,
    required this.onScheduleChanged,
    required this.onActiveDaysChanged,
    required this.onTimesPerWeekChanged,
  });

  final ScheduleType schedule;
  final List<int> activeDays;
  final int timesPerWeek;
  final ValueChanged<ScheduleType> onScheduleChanged;
  final ValueChanged<List<int>> onActiveDaysChanged;
  final ValueChanged<int> onTimesPerWeekChanged;

  static const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Schedule', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Daily'),
              selected: schedule == ScheduleType.daily,
              onSelected: (_) => onScheduleChanged(ScheduleType.daily),
            ),
            ChoiceChip(
              label: const Text('Weekdays'),
              selected: schedule == ScheduleType.weekdays,
              onSelected: (_) => onScheduleChanged(ScheduleType.weekdays),
            ),
            ChoiceChip(
              label: const Text('Pick days'),
              selected: schedule == ScheduleType.specificDays,
              onSelected: (_) => onScheduleChanged(ScheduleType.specificDays),
            ),
            ChoiceChip(
              label: const Text('X/week'),
              selected: schedule == ScheduleType.timesPerWeek,
              onSelected: (_) => onScheduleChanged(ScheduleType.timesPerWeek),
            ),
          ],
        ),
        if (schedule == ScheduleType.specificDays) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: List.generate(7, (index) {
              final selected = activeDays.contains(index);
              return FilterChip(
                label: Text(_dayLabels[index]),
                selected: selected,
                onSelected: (value) {
                  final updated = List<int>.from(activeDays);
                  if (value) {
                    updated.add(index);
                  } else {
                    updated.remove(index);
                  }
                  updated.sort();
                  onActiveDaysChanged(updated);
                },
              );
            }),
          ),
        ],
        if (schedule == ScheduleType.timesPerWeek) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: timesPerWeek.toDouble(),
                  min: 1,
                  max: 7,
                  divisions: 6,
                  label: '$timesPerWeek times',
                  onChanged: (v) => onTimesPerWeekChanged(v.round()),
                ),
              ),
              SizedBox(
                width: 80,
                child: Text(
                  '$timesPerWeek / week',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
