import 'package:flutter/material.dart';

import '../models/appointment_model.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';

class StatusChip extends StatelessWidget {
  final AppointmentModel? appointment;

  final bool forceConfirmed;

  const StatusChip({super.key, this.appointment, this.forceConfirmed = false});

  @override
  Widget build(BuildContext context) {
    String text;
    Color color;
    Color background;

    if (forceConfirmed || appointment!.isUpcoming) {
      text = tr('Confirmed');
      color = AppColors.success;
      background = AppColors.successLight;
    } else if (appointment!.isCompleted) {
      text = tr('Completed');
      color = AppColors.primary;
      background = AppColors.primaryLight;
    } else {
      text = tr('Cancelled');
      color = AppColors.danger;
      background = AppColors.dangerLight;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}
