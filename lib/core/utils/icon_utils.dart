import 'package:flutter/material.dart';

const _iconMap = <int, IconData>{
  0xe86c: Icons.check_circle_outline,
  0xe939: Icons.fitness_center,
  0xf07d: Icons.water_drop_outlined,
  0xe865: Icons.menu_book_outlined,
  0xe878: Icons.bedtime_outlined,
  0xe566: Icons.directions_run,
  0xe8f4: Icons.self_improvement,
  0xefef: Icons.local_cafe_outlined,
  0xe405: Icons.music_note_outlined,
  0xe3ae: Icons.brush_outlined,
  0xea35: Icons.eco_outlined,
  0xe324: Icons.phone_android_outlined,
};

IconData habitIcon(int codePoint) {
  return _iconMap[codePoint] ?? Icons.check_circle_outline;
}
