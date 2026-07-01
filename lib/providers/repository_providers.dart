import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/habit_repository.dart';
import '../data/repositories/hive_habit_repository.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  throw UnimplementedError('habitRepositoryProvider must be overridden');
});

Future<HabitRepository> initRepository() async {
  return HiveHabitRepository.open();
}
