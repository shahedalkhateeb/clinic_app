import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/appointment_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_image.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/status_chip.dart';
import '../doctors/evaluation_screen.dart';
import '../messages/chat_screen.dart';
import 'booking_screen.dart';
import 'cancel_appointment_screen.dart';

class BookingDetailsScreen extends StatelessWidget {
  final int appointmentId;

  const BookingDetailsScreen({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context) {
    final appointment =
        context.watch<AppointmentProvider>().findById(appointmentId);

    if (appointment == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final doctor = appointment.doctor;

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr('Booking details')),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: AppStyles.tileDecoration,
                      child: Column(
                        children: [
                          AppImage(path: doctor.image, size: 52),
                          const SizedBox(height: 6),
                          Text(
                            tr(doctor.name),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            tr(doctor.specialty ?? ''),
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textGrey),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _info(
                      tr('Date and time'),
                      DateFormatter.displayDateTime(
                        appointment.appointmentDate,
                        appointment.appointmentTime,
                      ),
                    ),
                    _info(tr('Department'),
                        tr(appointment.departmentName ?? '')),
                    _info(tr('Type of visit'),
                        tr('Initial examination - Clinic')),
                    _info(tr('Location'), tr('Elite Medical Clinic')),
                    _info(tr('Booking number'), appointment.bookingNumber),
                    _info(
                      tr('Consultation fee'),
                      '${doctor.price.toStringAsFixed(0)}${AppStyles.currency}',
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: StatusChip(appointment: appointment),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      style: AppStyles.lightButton,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => ChatScreen(doctor: doctor)),
                      ),
                      child: Text(tr('Contacting the doctor')),
                    ),
                    const SizedBox(height: 12),
                    if (appointment.isUpcoming)
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: AppStyles.lightButton,
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => BookingScreen(
                                    doctor: doctor,
                                    rescheduleAppointment: appointment,
                                  ),
                                ),
                              ),
                              child: Text(tr('Rescheduling')),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.dangerLight,
                                foregroundColor: AppColors.danger,
                                minimumSize: const Size(double.infinity, 46),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CancelAppointmentScreen(
                                      appointment: appointment),
                                ),
                              ),
                              child: Text(tr('Cancel')),
                            ),
                          ),
                        ],
                      ),
                    if (appointment.isCompleted)
                      ElevatedButton(
                        style: AppStyles.primaryButton,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => EvaluationScreen(doctor: doctor),
                          ),
                        ),
                        child: Text(tr('Evaluate the doctor')),
                      ),
                    if (appointment.isCancelled)
                      ElevatedButton(
                        style: AppStyles.primaryButton,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BookingScreen(doctor: doctor),
                          ),
                        ),
                        child: Text(tr('Book again')),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(fontSize: 12, color: AppColors.textDark)),
        ],
      ),
    );
  }
}
