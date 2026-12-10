import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  final Color? circleColor;
  final bool safeArea;

  const AppBackground({
    super.key,
    required this.child,
    this.circleColor,
    this.safeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = circleColor ?? AppColors.primaryLight;
    return Container(
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          PositionedDirectional(top: -70, end: -70, child: _circle(200, color)),
          PositionedDirectional(
              bottom: -70, start: -70, child: _circle(180, color)),
          safeArea ? SafeArea(child: child) : child,
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
