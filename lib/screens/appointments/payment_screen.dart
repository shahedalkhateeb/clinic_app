import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/doctor_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/app_background.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/option_tile.dart';
import '../../widgets/screen_header.dart';
import 'booking_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  final DoctorModel doctor;
  final String date;
  final String time;

  const PaymentScreen({
    super.key,
    required this.doctor,
    required this.date,
    required this.time,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardController = TextEditingController();
  final _cvvController = TextEditingController();
  final _expiryController = TextEditingController();
  late String _method;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _method = context.read<SettingsProvider>().defaultPayment;
  }

  @override
  void dispose() {
    _cardController.dispose();
    _cvvController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  String? _validateExpiry(String? value) {
    final v = value?.trim() ?? '';
    final match = RegExp(r'^(0[1-9]|1[0-2])\/(\d{2})$').firstMatch(v);
    if (match == null) return tr('Use MM/YY');
    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    final now = DateTime.now();
    if (year < now.year || (year == now.year && month < now.month)) {
      return tr('Card expired');
    }
    return null;
  }

  Future<void> _confirm() async {
    if (_method == 'card' && !_formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().currentUser!;
    setState(() => _isSaving = true);

    final appointmentId =
        await context.read<AppointmentProvider>().bookAppointment(
              userId: user.id!,
              doctorId: widget.doctor.id!,
              date: widget.date,
              time: widget.time,
            );
    if (!mounted) return;

    if (appointmentId == null) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Booking failed, please try again')),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    await context.read<NotificationProvider>().addNotification(
          userId: user.id!,
          title: 'Booking confirmed',
          body: tr('Your appointment with {doctor} on {date} is confirmed', {
            'doctor': tr(widget.doctor.name),
            'date': DateFormatter.displayDateTime(widget.date, widget.time),
          }),
          enabled: context.read<SettingsProvider>().notificationsOn,
        );
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => BookingSuccessScreen(appointmentId: appointmentId),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr('Payment')),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OptionTile(
                        title: tr('Credit card'),
                        icon: Icons.credit_card,
                        selected: _method == 'card',
                        onTap: () => setState(() => _method = 'card'),
                      ),
                      OptionTile(
                        title: tr('Apple Pay'),
                        icon: Icons.apple,
                        selected: _method == 'apple',
                        onTap: () => setState(() => _method = 'apple'),
                      ),
                      OptionTile(
                        title: tr('Cash payment at the clinic'),
                        icon: Icons.payments_outlined,
                        selected: _method == 'cash',
                        onTap: () => setState(() => _method = 'cash'),
                      ),
                      if (_method == 'card') ...[
                        const SizedBox(height: 6),
                        Text(tr('Card details'),
                            style: AppStyles.sectionTitle
                                .copyWith(fontSize: 17)),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _cardController,
                          keyboardType: TextInputType.number,
                          maxLength: 16,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          style: TextStyle(color: AppColors.textDark),
                          decoration: AppStyles.inputDecoration(
                              hint: tr('Card number')),
                          validator: (v) => (v ?? '').length != 16
                              ? tr('Card number must be 16 digits')
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _cvvController,
                                keyboardType: TextInputType.number,
                                maxLength: 3,
                                obscureText: true,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                style: TextStyle(color: AppColors.textDark),
                                decoration:
                                    AppStyles.inputDecoration(hint: 'CVV'),
                                validator: (v) => (v ?? '').length != 3
                                    ? tr('3 digits')
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _expiryController,
                                keyboardType: TextInputType.datetime,
                                maxLength: 5,
                                style: TextStyle(color: AppColors.textDark),
                                decoration:
                                    AppStyles.inputDecoration(hint: 'MM/YY'),
                                validator: _validateExpiry,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_method == 'apple')
                        Text(
                          tr('You will confirm the payment with Apple Pay.'),
                          style: AppStyles.subtitle,
                        ),
                      if (_method == 'cash')
                        Text(
                          tr('You will pay at the clinic reception on the day of your appointment.'),
                          style: AppStyles.subtitle,
                        ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: AppStyles.cardDecoration,
                        child: Column(
                          children: [
                            _summaryRow(tr('Doctor'), tr(widget.doctor.name)),
                            _summaryRow(
                              tr('Date and time'),
                              DateFormatter.displayDateTime(
                                  widget.date, widget.time),
                            ),
                            _summaryRow(
                              tr('Consultation fee'),
                              '${widget.doctor.price.toStringAsFixed(0)}${AppStyles.currency}',
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      LoadingButton(
                        text: _method == 'cash'
                            ? tr('Confirm booking')
                            : tr('Pay and confirm booking'),
                        isLoading: _isSaving,
                        onPressed: _confirm,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                color: bold ? AppColors.primary : AppColors.textDark,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
