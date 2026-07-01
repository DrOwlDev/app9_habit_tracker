import 'package:flutter/material.dart';

class ColorIconPicker extends StatelessWidget {
  const ColorIconPicker({
    super.key,
    required this.colorValue,
    required this.iconCodePoint,
    required this.onColorChanged,
    required this.onIconChanged,
  });

  final int colorValue;
  final int iconCodePoint;
  final ValueChanged<int> onColorChanged;
  final ValueChanged<int> onIconChanged;

  static const _colors = [
    0xFF6750A4,
    0xFF006A6A,
    0xFF7D5260,
    0xFF386A20,
    0xFFB3261E,
    0xFF006493,
    0xFF984061,
    0xFF5D4037,
  ];

  static const _icons = [
    Icons.check_circle_outline,
    Icons.fitness_center,
    Icons.water_drop_outlined,
    Icons.menu_book_outlined,
    Icons.bedtime_outlined,
    Icons.directions_run,
    Icons.self_improvement,
    Icons.local_cafe_outlined,
    Icons.music_note_outlined,
    Icons.brush_outlined,
    Icons.eco_outlined,
    Icons.phone_android_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Color', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _colors.map((c) {
            final selected = c == colorValue;
            return GestureDetector(
              onTap: () => onColorChanged(c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Color(c),
                  shape: BoxShape.circle,
                  border: selected
                      ? Border.all(
                          color: Theme.of(context).colorScheme.onSurface,
                          width: 3,
                        )
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text('Icon', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _icons.map((icon) {
            final selected = icon.codePoint == iconCodePoint;
            return IconButton.filledTonal(
              isSelected: selected,
              onPressed: () => onIconChanged(icon.codePoint),
              icon: Icon(icon),
            );
          }).toList(),
        ),
      ],
    );
  }
}
