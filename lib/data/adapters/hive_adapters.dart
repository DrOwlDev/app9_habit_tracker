import 'package:hive/hive.dart';

import '../models/habit.dart';
import '../models/habit_completion.dart';

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 0;

  @override
  Habit read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    return Habit(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String?,
      type: HabitType.values[fields[3] as int],
      targetCount: fields[4] as int,
      schedule: ScheduleType.values[fields[5] as int],
      activeDays: (fields[6] as List).cast<int>(),
      timesPerWeek: fields[7] as int,
      colorValue: fields[8] as int,
      iconCodePoint: fields[9] as int,
      createdAt: fields[10] as DateTime,
      sortOrder: fields[11] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.type.index)
      ..writeByte(4)
      ..write(obj.targetCount)
      ..writeByte(5)
      ..write(obj.schedule.index)
      ..writeByte(6)
      ..write(obj.activeDays)
      ..writeByte(7)
      ..write(obj.timesPerWeek)
      ..writeByte(8)
      ..write(obj.colorValue)
      ..writeByte(9)
      ..write(obj.iconCodePoint)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.sortOrder);
  }
}

class HabitCompletionAdapter extends TypeAdapter<HabitCompletion> {
  @override
  final int typeId = 1;

  @override
  HabitCompletion read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    return HabitCompletion(
      habitId: fields[0] as String,
      dateKey: fields[1] as String,
      count: fields[2] as int,
    );
  }

  @override
  void write(BinaryWriter writer, HabitCompletion obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.habitId)
      ..writeByte(1)
      ..write(obj.dateKey)
      ..writeByte(2)
      ..write(obj.count);
  }
}

void registerHiveAdapters() {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(HabitAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(HabitCompletionAdapter());
  }
}
