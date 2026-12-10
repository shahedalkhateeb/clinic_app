import 'package:flutter/material.dart';

import '../models/appointment_model.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';
import '../utils/date_formatter.dart';
import 'app_image.dart';
import 'status_chip.dart';

class AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback? onTap;
  final bool forceConfirmed;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.forceConfirmed = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: AppStyles.cardDecoration,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  AppImage(path: appointment.doctorImage, size: 40),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(appointment.doctorName ?? ''),
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textDark),
                        ),
                        Text(
                          '${tr(appointment.doctorSpecialty ?? '')} • ${tr(appointment.departmentName ?? '')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textGrey),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(
                    appointment: appointment,
                    forceConfirmed: forceConfirmed,
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                DateFormatter.displayDateTime(
                  appointment.appointmentDate,
                  appointment.appointmentTime,
                ),
                style: TextStyle(fontSize: 11, color: AppColors.textDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
