import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  final ValueChanged<double>? onChanged;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 13,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final stars = <Widget>[];
    for (int i = 1; i <= 5; i++) {
      IconData icon;
      if (rating >= i) {
        icon = Icons.star_rounded;
      } else if (rating >= i - 0.5) {
        icon = Icons.star_half_rounded;
      } else {
        icon = Icons.star_outline_rounded;
      }
      final star = Icon(icon, size: size, color: AppColors.star);
      stars.add(
        onChanged == null
            ? star
            : GestureDetector(
                onTap: () => onChanged!(i.toDouble()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: star,
                ),
              ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: stars);
  }
}
