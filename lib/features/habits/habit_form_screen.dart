import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/habit.dart';
import '../../providers/habit_providers.dart';
import 'widgets/color_icon_picker.dart';
import 'widgets/schedule_picker.dart';

class HabitFormScreen extends ConsumerStatefulWidget {
  const HabitFormScreen({super.key, this.habit});

  final Habit? habit;

  @override
  ConsumerState<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends ConsumerState<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  late HabitType _type;
  late int _targetCount;
  late ScheduleType _schedule;
  late List<int> _activeDays;
  late int _timesPerWeek;
  late int _colorValue;
  late int _iconCodePoint;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit ?? createDefaultHabit();
    _nameController = TextEditingController(text: habit.name);
    _descriptionController =
        TextEditingController(text: habit.description ?? '');
    _type = habit.type;
    _targetCount = habit.targetCount;
    _schedule = habit.schedule;
    _activeDays = List<int>.from(habit.activeDays);
    _timesPerWeek = habit.timesPerWeek;
    _colorValue = habit.colorValue;
    _iconCodePoint = habit.iconCodePoint;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Habit' : 'New Habit'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Drink water',
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            Text('Type', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<HabitType>(
              segments: const [
                ButtonSegment(
                  value: HabitType.binary,
                  label: Text('Done / Not done'),
                  icon: Icon(Icons.check),
                ),
                ButtonSegment(
                  value: HabitType.counter,
                  label: Text('Counter'),
                  icon: Icon(Icons.exposure_plus_1),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) {
                setState(() {
                  _type = selection.first;
                  if (_type == HabitType.binary) {
                    _targetCount = 1;
                  } else if (_targetCount < 2) {
                    _targetCount = 8;
                  }
                });
              },
            ),
            if (_type == HabitType.counter) ...[
              const SizedBox(height: 16),
              Text(
                'Daily target: $_targetCount',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Slider(
                value: _targetCount.toDouble(),
                min: 2,
                max: 20,
                divisions: 18,
                label: '$_targetCount',
                onChanged: (v) => setState(() => _targetCount = v.round()),
              ),
            ],
            const SizedBox(height: 20),
            SchedulePicker(
              schedule: _schedule,
              activeDays: _activeDays,
              timesPerWeek: _timesPerWeek,
              onScheduleChanged: (ScheduleType s) =>
                  setState(() => _schedule = s),
              onActiveDaysChanged: (d) => setState(() => _activeDays = d),
              onTimesPerWeekChanged: (t) => setState(() => _timesPerWeek = t),
            ),
            const SizedBox(height: 20),
            ColorIconPicker(
              colorValue: _colorValue,
              iconCodePoint: _iconCodePoint,
              onColorChanged: (c) => setState(() => _colorValue = c),
              onIconChanged: (i) => setState(() => _iconCodePoint = i),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Update Habit' : 'Create Habit'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_schedule == ScheduleType.specificDays && _activeDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one day')),
      );
      return;
    }

    final notifier = ref.read(habitListNotifierProvider.notifier);
    final state = ref.read(habitListNotifierProvider);

    final habit = (widget.habit ?? createDefaultHabit()).copyWith(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      type: _type,
      targetCount: _type == HabitType.binary ? 1 : _targetCount,
      schedule: _schedule,
      activeDays: _activeDays,
      timesPerWeek: _timesPerWeek,
      colorValue: _colorValue,
      iconCodePoint: _iconCodePoint,
      sortOrder: widget.habit?.sortOrder ?? state.habits.length,
    );

    if (_isEditing) {
      await notifier.updateHabit(habit);
    } else {
      await notifier.addHabit(habit);
    }

    if (mounted) Navigator.of(context).pop();
  }
}
