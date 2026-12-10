import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/appointment_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/app_globals.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/app_background.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/option_tile.dart';
import '../../widgets/screen_header.dart';
import '../home/home_screen.dart';

class CancelAppointmentScreen extends StatefulWidget {
  final AppointmentModel appointment;

  const CancelAppointmentScreen({super.key, required this.appointment});

  @override
  State<CancelAppointmentScreen> createState() =>
      _CancelAppointmentScreenState();
}

class _CancelAppointmentScreenState extends State<CancelAppointmentScreen> {
  static const _reasons = [
    'Emergency situation',
    'I changed my mind',
    'I booked a second appointment',
    'Another reason',
  ];

  String _reason = _reasons.first;
  final _notesController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {
    final user = context.read<AuthProvider>().currentUser!;
    setState(() => _isSaving = true);

    await context
        .read<AppointmentProvider>()
        .cancelAppointment(widget.appointment.id!, user.id!);
    if (!mounted) return;

    final notes = _notesController.text.trim();
    await context.read<NotificationProvider>().addNotification(
          userId: user.id!,
          title: 'Appointment cancelled',
          body: tr('Your appointment with {doctor} on {date} was cancelled. Reason: {reason}', {
            'doctor': tr(widget.appointment.doctorName ?? ''),
            'date': DateFormatter.displayDateTime(
              widget.appointment.appointmentDate,
              widget.appointment.appointmentTime,
            ),
            'reason': notes.isEmpty ? tr(_reason) : '${tr(_reason)} - $notes',
          }),
          enabled: context.read<SettingsProvider>().notificationsOn,
        );
    if (!mounted) return;

    showMessage(tr('Appointment cancelled'));
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen(initialIndex: 1)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr('Cancel appointments')),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(40, 8, 40, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Why do you want to cancel the appointment?'),
                      style: AppStyles.sectionTitle.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ..._reasons.map(
                      (reason) => OptionTile(
                        title: tr(reason),
                        selected: _reason == reason,
                        onTap: () => setState(() => _reason = reason),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(tr('Additional notes (optional)'),
                        style: AppStyles.sectionTitle.copyWith(fontSize: 13)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      maxLines: 4,
                      style: TextStyle(color: AppColors.textDark),
                      decoration: AppStyles.inputDecoration(),
                    ),
                    const SizedBox(height: 32),
                    LoadingButton(
                      text: tr('Cancellation Confirmation'),
                      isLoading: _isSaving,
                      onPressed: _cancel,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        textStyle: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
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
}
