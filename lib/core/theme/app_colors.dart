import 'package:flutter/material.dart';

/// Brand palette derived from the Habit Streak app icon.
abstract final class AppColors {
  static const cyan = Color(0xFF00C9FF);
  static const blue = Color(0xFF3D5AFE);
  static const purple = Color(0xFF7C4DFF);
  static const deepPurple = Color(0xFF5B3FD4);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cyan, blue, purple],
  );

  static const softGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFE8F4FF),
      Color(0xFFF3EEFF),
      Color(0xFFFAFAFA),
    ],
    stops: [0.0, 0.45, 1.0],
  );
}
