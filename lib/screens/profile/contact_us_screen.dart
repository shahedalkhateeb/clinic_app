import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_background.dart';
import '../../widgets/labeled_text_field.dart';
import '../../widgets/screen_header.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthProvider>().currentUser!;

    await context.read<NotificationProvider>().addNotification(
          userId: user.id!,
          title: 'Message received',
          body: tr('We received your message "{subject}" and will reply soon.',
              {'subject': _subjectController.text.trim()}),
          enabled: context.read<SettingsProvider>().notificationsOn,
        );
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('Your message was sent, thank you')),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr('Contact us')),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _contactRow(Icons.phone_outlined, '+962 6 555 0101'),
                      _contactRow(Icons.email_outlined, 'info@elite-clinic.com'),
                      _contactRow(Icons.location_on_outlined,
                          tr('Elite Medical Clinic')),
                      _contactRow(Icons.access_time,
                          tr('Every day 9:00 AM - 5:00 PM')),
                      const SizedBox(height: 18),
                      LabeledTextField(
                        label: tr('Subject'),
                        controller: _subjectController,
                        validator: (v) => Validators.required(v, 'subject'),
                      ),
                      Text(tr('Message'), style: AppStyles.label),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _messageController,
                        maxLines: 5,
                        style: TextStyle(color: AppColors.textDark),
                        decoration: AppStyles.inputDecoration(),
                        validator: (v) => Validators.required(v, 'message'),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: AppStyles.primaryButton,
                        onPressed: _send,
                        child: Text(tr('Send')),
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

  Widget _contactRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(text, style: TextStyle(fontSize: 14, color: AppColors.textDark)),
        ],
      ),
    );
  }
}
