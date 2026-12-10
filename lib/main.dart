import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/appointment_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/department_provider.dart';
import 'providers/doctor_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/message_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/review_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'utils/app_globals.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settingsProvider = SettingsProvider();
  await settingsProvider.load();

  runApp(ClinicApp(settingsProvider: settingsProvider));
}

class ClinicApp extends StatelessWidget {
  final SettingsProvider settingsProvider;

  const ClinicApp({super.key, required this.settingsProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DepartmentProvider()),
        ChangeNotifierProvider(create: (_) => DoctorProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const _AppView(),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isLoggedIn = context.read<AuthProvider>().isLoggedIn;

    return MaterialApp(
      key: ValueKey(settings.appKey),
      title: 'My doctor',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      theme: ThemeData(
        useMaterial3: true,
        brightness: settings.isDark ? Brightness.dark : Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          brightness: settings.isDark ? Brightness.dark : Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.background,
      ),
      builder: (context, child) => Directionality(
        textDirection:
            settings.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: isLoggedIn
          ? const HomeScreen(initialIndex: 3, openSettings: true)
          : const SplashScreen(),
    );
  }
}
