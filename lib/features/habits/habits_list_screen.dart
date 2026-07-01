import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_gradient_background.dart';
import '../../core/utils/icon_utils.dart';
import '../../data/models/habit.dart';
import '../../domain/schedule_evaluator.dart';
import '../../providers/habit_providers.dart';
import 'habit_detail_screen.dart';
import 'habit_form_screen.dart';

const _scheduleEvaluator = ScheduleEvaluator();

class HabitsListScreen extends ConsumerWidget {
  const HabitsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitListNotifierProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const BrandedAppBar(title: 'Habits'),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.habits.isEmpty
              ? _EmptyHabitsList(
                  onAdd: () => _openForm(context),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: state.habits.length,
                  onReorder: (oldIndex, newIndex) {
                    ref
                        .read(habitListNotifierProvider.notifier)
                        .reorderHabits(oldIndex, newIndex);
                  },
                  itemBuilder: (context, index) {
                    final habit = state.habits[index];
                    return _HabitListTile(
                      key: ValueKey(habit.id),
                      index: index,
                      habit: habit,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => HabitDetailScreen(habitId: habit.id),
                        ),
                      ),
                      onLongPress: () => _showActions(context, ref, habit),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openForm(BuildContext context, {Habit? habit}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HabitFormScreen(habit: habit),
      ),
    );
  }

  void _showActions(BuildContext context, WidgetRef ref, Habit habit) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _openForm(context, habit: habit);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () async {
                Navigator.pop(context);
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete habit?'),
                    content: Text(
                      'Delete "${habit.name}" and all its history?',
                    ),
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
                  await ref
                      .read(habitListNotifierProvider.notifier)
                      .deleteHabit(habit.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitListTile extends StatelessWidget {
  const _HabitListTile({
    super.key,
    required this.index,
    required this.habit,
    required this.onTap,
    required this.onLongPress,
  });

  final int index;
  final Habit habit;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.colorValue);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        onLongPress: onLongPress,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            habitIcon(habit.iconCodePoint),
            color: color,
          ),
        ),
        title: Text(habit.name),
        subtitle: Text(_scheduleEvaluator.scheduleLabel(habit)),
        trailing: ReorderableDragStartListener(
          index: index,
          child: const Icon(Icons.drag_handle),
        ),
      ),
    );
  }
}

class _EmptyHabitsList extends StatelessWidget {
  const _EmptyHabitsList({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.list_alt,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          const Text('No habits to manage'),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: onAdd,
            child: const Text('Add Habit'),
          ),
        ],
      ),
    );
  }
}
