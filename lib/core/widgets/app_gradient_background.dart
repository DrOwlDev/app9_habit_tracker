import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Soft branded gradient behind primary screens.
class AppGradientBackground extends StatelessWidget {
  const AppGradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.softGradient),
      child: child,
    );
  }
}

/// Branded app bar with gradient tint.
class BrandedAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandedAppBar({
    super.key,
    required this.title,
    this.actions,
  });

  final String title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      centerTitle: false,
      actions: actions,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              AppColors.cyan,
              AppColors.blue,
              AppColors.purple,
            ],
          ),
        ),
      ),
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
    );
  }
}
