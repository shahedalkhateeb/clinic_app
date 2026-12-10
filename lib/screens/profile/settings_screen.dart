import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/settings_provider.dart';
import '../../utils/app_strings.dart';
import '../../widgets/app_background.dart';
import '../../widgets/menu_item.dart';
import '../../widgets/screen_header.dart';
import 'contact_us_screen.dart';
import 'info_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr('Setting')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                children: [
                  MenuItem(
                    title: tr('Notifications'),
                    switchValue: settings.notificationsOn,
                    onSwitchChanged: settings.setNotifications,
                  ),
                  MenuItem(
                    title: tr('Night mode'),
                    switchValue: settings.isDark,
                    onSwitchChanged: settings.setDarkMode,
                  ),
                  MenuItem(
                    title: tr('Message alerts'),
                    switchValue: settings.messageAlertsOn,
                    onSwitchChanged: settings.setMessageAlerts,
                  ),
                  MenuItem(
                    title: tr('Language: العربية'),
                    switchValue: settings.isArabic,
                    onSwitchChanged: settings.setArabic,
                  ),
                  MenuItem(
                    title: tr('Privacy'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => InfoScreen(
                          title: tr('Privacy'),
                          paragraphs: const [
                            'All your data is saved only on this device in a local SQLite database.',
                            'The app does not use the internet and does not send your data to any server.',
                            'Card details in the payment screen are only checked and never saved.',
                            'You can delete all your data by uninstalling the app.',
                          ],
                        ),
                      ),
                    ),
                  ),
                  MenuItem(
                    title: tr('About the app'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => InfoScreen(
                          title: tr('About the app'),
                          paragraphs: const [
                            'My doctor is an app for booking appointments at Elite Medical Clinic.',
                            'Browse the medical departments, choose a doctor, book a time, and follow your bookings.',
                            'Built with Flutter, Provider and SQLite as a training project.',
                            'Version 1.0.0',
                          ],
                        ),
                      ),
                    ),
                  ),
                  MenuItem(
                    title: tr('Contact us'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const ContactUsScreen()),
                    ),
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
