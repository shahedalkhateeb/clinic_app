import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/doctor_model.dart';
import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';
import 'app_image.dart';
import 'star_rating.dart';

class DoctorCard extends StatelessWidget {
  final DoctorModel doctor;
  final VoidCallback? onTap;
  final bool showFavorite;

  const DoctorCard({
    super.key,
    required this.doctor,
    this.onTap,
    this.showFavorite = true,
  });

  @override
  Widget build(BuildContext context) {
    final favoriteProvider = context.watch<FavoriteProvider>();
    final isFavorite = favoriteProvider.isFavorite(doctor.id);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 12, 10),
        decoration: AppStyles.cardDecoration,
        child: Row(
          children: [
            AppImage(path: doctor.image, size: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(doctor.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr(doctor.specialty ?? ''),
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr('{n} years experience', {'n': '${doctor.experience}'}),
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      StarRating(rating: doctor.rating),
                      const SizedBox(width: 4),
                      Text(
                        doctor.rating.toStringAsFixed(1),
                        style:
                            TextStyle(fontSize: 11, color: AppColors.textGrey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (showFavorite)
                  GestureDetector(
                    onTap: () {
                      final user = context.read<AuthProvider>().currentUser;
                      if (user == null) return;
                      favoriteProvider.toggleFavorite(user.id!, doctor);
                    },
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? AppColors.heart : AppColors.textGrey,
                      size: 22,
                    ),
                  )
                else
                  const SizedBox(height: 22),
                const SizedBox(height: 18),
                Text(
                  '${doctor.price.toStringAsFixed(0)}${AppStyles.currency}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
