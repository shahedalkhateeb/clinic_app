import 'package:flutter/material.dart';

import '../models/department_model.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';

class DepartmentCard extends StatelessWidget {
  final DepartmentModel department;
  final VoidCallback onTap;
  final double iconSize;

  const DepartmentCard({
    super.key,
    required this.department,
    required this.onTap,
    this.iconSize = 30,
  });

  static String imageFor(String name) {
    switch (name) {
      case 'Cardiology':
        return 'assets/images/departments/cardiology.png';
      case 'Dentistry':
        return 'assets/images/departments/dentistry.png';
      case 'Ophthalmology':
        return 'assets/images/departments/ophthalmology.png';
      case 'Dermatology':
        return 'assets/images/departments/dermatology.png';
      case 'Orthopedics':
        return 'assets/images/departments/orthopedics.png';
      case 'Pediatrics':
        return 'assets/images/departments/pediatrics.png';
      case 'Urology':
        return 'assets/images/departments/urology.png';
      case 'Gynecology and Obstetrics':
        return 'assets/images/departments/gynecology.png';
      default:
        return department_default;
    }
  }

  static const String department_default = '';

  static IconData iconFor(String name) {
    switch (name) {
      case 'Cardiology':
        return Icons.favorite;
      case 'Dentistry':
        return Icons.medical_services_outlined;
      case 'Ophthalmology':
        return Icons.visibility_outlined;
      case 'Dermatology':
        return Icons.face_retouching_natural_outlined;
      case 'Orthopedics':
        return Icons.accessibility_new;
      case 'Pediatrics':
        return Icons.child_care;
      case 'Urology':
        return Icons.water_drop_outlined;
      case 'Gynecology and Obstetrics':
        return Icons.pregnant_woman;
      default:
        return Icons.local_hospital_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      iconFor(department.name),
      size: iconSize,
      color: department.name == 'Cardiology'
          ? AppColors.heart
          : AppColors.primary,
    );

    final path = imageFor(department.name);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: AppStyles.tileDecoration,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            path.isEmpty
                ? icon
                : Image.asset(
              path,
              width: iconSize + 4,
              height: iconSize + 4,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('Department image not found: $path -> $error');
                return icon;
              },
            ),
            const SizedBox(height: 8),
            Text(
              tr(department.name),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: AppColors.textDark),
            ),
          ],
        ),
      ),
    );
  }
}
