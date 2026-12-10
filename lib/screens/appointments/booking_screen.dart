import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/appointment_model.dart';
import '../../models/doctor_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/app_globals.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/app_background.dart';
import '../../widgets/doctor_card.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/screen_header.dart';
import '../home/home_screen.dart';
import 'payment_screen.dart';

class BookingScreen extends StatefulWidget {
  final DoctorModel doctor;
  final AppointmentModel? rescheduleAppointment;

  const BookingScreen({
    super.key,
    required this.doctor,
    this.rescheduleAppointment,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const List<String> _times = [
    '10:00', '10:30', '11:00', '11:30', '12:00',
    '12:30', '13:00', '13:30', '14:00',
  ];

  late final List<DateTime> _days;

  DateTime? _selectedDay;
  String? _selectedTime;
  bool _isSaving = false;

  bool get _isReschedule => widget.rescheduleAppointment != null;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _days = List.generate(
      6,
      (i) => DateTime(today.year, today.month, today.day + i + 1),
    );
  }

  Future<void> _next() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null || _selectedDay == null || _selectedTime == null) return;

    final appointmentProvider = context.read<AppointmentProvider>();
    final date = DateFormatter.toDbFormat(_selectedDay!);

    if (appointmentProvider.isAlreadyBooked(
        widget.doctor.id!, date, _selectedTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('You already booked this time with this doctor')),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    if (!_isReschedule) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaymentScreen(
            doctor: widget.doctor,
            date: date,
            time: _selectedTime!,
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    await appointmentProvider.rescheduleAppointment(
      appointmentId: widget.rescheduleAppointment!.id!,
      userId: user.id!,
      date: date,
      time: _selectedTime!,
    );
    if (!mounted) return;

    await context.read<NotificationProvider>().addNotification(
          userId: user.id!,
          title: 'Appointment rescheduled',
          body: tr('Your appointment with {doctor} is now on {date}', {
            'doctor': tr(widget.doctor.name),
            'date': DateFormatter.displayDateTime(date, _selectedTime!),
          }),
          enabled: context.read<SettingsProvider>().notificationsOn,
        );
    if (!mounted) return;

    showMessage(tr('Appointment rescheduled successfully'),
        color: AppColors.success);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen(initialIndex: 1)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canContinue =
        _selectedDay != null && _selectedTime != null && !_isSaving;

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: _isReschedule ? tr('Rescheduling') : tr('Choose a date'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DoctorCard(doctor: widget.doctor, showFavorite: false),
                    const SizedBox(height: 20),
                    Text(tr('Choose the day'), style: AppStyles.sectionTitle),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _days.map(_buildDayTile).toList(),
                    ),
                    const SizedBox(height: 22),
                    Text(tr('Time selection'), style: AppStyles.sectionTitle),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _times.map(_buildTimeChip).toList(),
                    ),
                    const SizedBox(height: 36),
                    LoadingButton(
                      text: _isReschedule ? tr('Save new time') : tr('Next'),
                      isLoading: _isSaving,
                      onPressed: canContinue ? _next : null,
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

  Widget _buildDayTile(DateTime day) {
    final isSelected = _selectedDay == day;
    final textColor = isSelected ? Colors.white : AppColors.textDark;
    return GestureDetector(
      onTap: () => setState(() => _selectedDay = day),
      child: Container(
        width: 70,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.primaryLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(DateFormatter.dayName(day),
                style: TextStyle(fontSize: 10, color: textColor)),
            const SizedBox(height: 6),
            Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeChip(String time) {
    final isSelected = _selectedTime == time;
    return GestureDetector(
      onTap: () => setState(() => _selectedTime = time),
      child: Container(
        width: 64,
        padding: const EdgeInsets.symmetric(vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.chipGrey,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          DateFormatter.shortTime(time),
          style: TextStyle(
            fontSize: 12,
            color: isSelected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
