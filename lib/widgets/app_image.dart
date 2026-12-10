import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class AppImage extends StatelessWidget {
  final String? path;
  final double size;
  final IconData fallbackIcon;

  const AppImage({
    super.key,
    required this.path,
    this.size = 44,
    this.fallbackIcon = Icons.person,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      color: AppColors.primaryLight,
      child: Icon(fallbackIcon, color: AppColors.primary, size: size * 0.55),
    );

    return ClipOval(
      child: (path == null || path!.isEmpty)
          ? fallback
          : Image.asset(
              path!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
    );
  }
}

class LetterAvatar extends StatelessWidget {
  final String name;
  final double size;

  const LetterAvatar({super.key, required this.name, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final letter = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        shape: BoxShape.circle,
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
