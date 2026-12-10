import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';

class SettingsProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  bool _isDark = false;
  bool _isArabic = false;
  bool _notificationsOn = true;
  bool _messageAlertsOn = true;
  bool _onboardingSeen = false;
  String _defaultPayment = 'card';

  bool get isDark => _isDark;
  bool get isArabic => _isArabic;
  bool get notificationsOn => _notificationsOn;
  bool get messageAlertsOn => _messageAlertsOn;
  bool get onboardingSeen => _onboardingSeen;
  String get defaultPayment => _defaultPayment;

  String get appKey => '${_isDark}_$_isArabic';

  Future<void> load() async {
    _isDark = (await _db.getSetting('dark_mode')) == '1';
    _isArabic = (await _db.getSetting('language')) == 'ar';
    _notificationsOn = (await _db.getSetting('notifications')) != '0';
    _messageAlertsOn = (await _db.getSetting('message_alerts')) != '0';
    _onboardingSeen = (await _db.getSetting('onboarding_seen')) == '1';
    _defaultPayment = await _db.getSetting('default_payment') ?? 'card';
    _apply();
  }

  void _apply() {
    AppColors.isDark = _isDark;
    AppStrings.isArabic = _isArabic;
  }

  Future<void> setDarkMode(bool value) async {
    _isDark = value;
    await _db.setSetting('dark_mode', value ? '1' : '0');
    _apply();
    notifyListeners();
  }

  Future<void> setArabic(bool value) async {
    _isArabic = value;
    await _db.setSetting('language', value ? 'ar' : 'en');
    _apply();
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    _notificationsOn = value;
    await _db.setSetting('notifications', value ? '1' : '0');
    notifyListeners();
  }

  Future<void> setMessageAlerts(bool value) async {
    _messageAlertsOn = value;
    await _db.setSetting('message_alerts', value ? '1' : '0');
    notifyListeners();
  }

  Future<void> setOnboardingSeen() async {
    _onboardingSeen = true;
    await _db.setSetting('onboarding_seen', '1');
  }

  Future<void> setDefaultPayment(String method) async {
    _defaultPayment = method;
    await _db.setSetting('default_payment', method);
    notifyListeners();
  }
}
