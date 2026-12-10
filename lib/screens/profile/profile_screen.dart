import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/message_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_image.dart';
import '../../widgets/menu_item.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';
import 'favorite_screen.dart';
import 'help_support_screen.dart';
import 'notifications_screen.dart';
import 'payment_methods_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback? onOpenBookings;

  const ProfileScreen({super.key, this.onOpenBookings});

  void _logout(BuildContext context) {
    context.read<AuthProvider>().logout();
    context.read<AppointmentProvider>().clear();
    context.read<FavoriteProvider>().clear();
    context.read<MessageProvider>().clear();
    context.read<NotificationProvider>().clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final unreadNotifications =
        context.watch<NotificationProvider>().unreadCount;

    return Container(
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PositionedDirectional(
            bottom: -70,
            start: -70,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 70, 20, 30),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(10)),
                  ),
                  child: Column(
                    children: [
                      LetterAvatar(name: user?.fullName ?? '', size: 84),
                      const SizedBox(height: 12),
                      Text(
                        user?.fullName ?? '',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '',
                        style:
                            TextStyle(fontSize: 16, color: AppColors.textDark),
                      ),
                      if ((user?.phone ?? '').isNotEmpty)
                        Text(
                          user!.phone!,
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textGrey),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(36, 26, 36, 24),
                  child: Column(
                    children: [
                      MenuItem(
                        title: tr('My bookings'),
                        onTap: onOpenBookings,
                      ),
                      MenuItem(
                        title: tr('Edit Profile'),
                        onTap: () =>
                            _open(context, const EditProfileScreen()),
                      ),
                      MenuItem(
                        title: tr('Payment methods'),
                        onTap: () =>
                            _open(context, const PaymentMethodsScreen()),
                      ),
                      MenuItem(
                        title: tr('Favorite'),
                        onTap: () => _open(context, const FavoriteScreen()),
                      ),
                      MenuItem(
                        title: tr('Notifications'),
                        badge: unreadNotifications,
                        onTap: () =>
                            _open(context, const NotificationsScreen()),
                      ),
                      MenuItem(
                        title: tr('Help and Support'),
                        onTap: () =>
                            _open(context, const HelpSupportScreen()),
                      ),
                      MenuItem(
                        title: tr('Setting'),
                        onTap: () => _open(context, const SettingsScreen()),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        style: AppStyles.dangerButton,
                        onPressed: () => _logout(context),
                        child: Text(tr('Logout')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
