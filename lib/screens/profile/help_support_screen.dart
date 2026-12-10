import 'package:flutter/material.dart';

import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_background.dart';
import '../../widgets/screen_header.dart';
import 'contact_us_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faq = [
    [
      'How do I book an appointment?',
      'Choose a department from the Home screen, choose a doctor, press "Book an appointment", pick a day and a time, then confirm.',
    ],
    [
      'How do I cancel an appointment?',
      'Open Bookings, tap the appointment, press "Cancel" and choose the reason.',
    ],
    [
      'Can I change the time of my appointment?',
      'Yes. Open the appointment details and press "Rescheduling".',
    ],
    [
      'How do I talk to my doctor?',
      'After booking, the doctor appears in Messages. You can also press "Message the doctor" on his page.',
    ],
    [
      'Is my data safe?',
      'Yes. All data is saved only on your device and the app works without the internet.',
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr('Help and Support')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  ..._faq.map(
                    (item) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: AppStyles.cardDecoration,
                      child: Theme(
                        data: Theme.of(context)
                            .copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          iconColor: AppColors.primary,
                          collapsedIconColor: AppColors.textDark,
                          title: Text(
                            tr(item[0]),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          children: [
                            Text(
                              tr(item[1]),
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: AppStyles.primaryButton,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const ContactUsScreen()),
                    ),
                    child: Text(tr('Contact us')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
