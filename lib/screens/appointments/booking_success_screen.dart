import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/appointment_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_background.dart';
import '../../widgets/appointment_card.dart';
import '../home/home_screen.dart';
import 'booking_details_screen.dart';

class BookingSuccessScreen extends StatelessWidget {
  final int appointmentId;

  const BookingSuccessScreen({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context) {
    final appointment =
        context.watch<AppointmentProvider>().findById(appointmentId);

    return Scaffold(
      body: AppBackground(
        circleColor: AppColors.primary,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check,
                          color: Colors.white, size: 34),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  tr('It was completed'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tr('You will receive a confirmation message for your appointment.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 22),
                if (appointment != null)
                  AppointmentCard(appointment: appointment),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: AppStyles.primaryButton,
                  onPressed: () {
                    final navigator = Navigator.of(context);
                    navigator.pushAndRemoveUntil(
                      MaterialPageRoute(
                          builder: (_) => const HomeScreen(initialIndex: 1)),
                      (route) => false,
                    );
                    navigator.push(
                      MaterialPageRoute(
                        builder: (_) =>
                            BookingDetailsScreen(appointmentId: appointmentId),
                      ),
                    );
                  },
                  child: Text(tr('View details')),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  ),
                  child: Text(
                    tr('Go to the main page'),
                    style: TextStyle(fontSize: 15, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
