import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app9_habit_tracker/app.dart';
import 'package:app9_habit_tracker/providers/habit_providers.dart';

void main() {
  testWidgets('App launches with navigation', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitListNotifierProvider.overrideWith(
            () => _TestHabitListNotifier(),
          ),
        ],
        child: const HabitTrackerApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('No habits yet'), findsOneWidget);
  });
}

class _TestHabitListNotifier extends HabitListNotifier {
  @override
  HabitListState build() {
    return const HabitListState(
      habits: [],
      completionsByHabit: {},
      isLoading: false,
    );
  }
}
