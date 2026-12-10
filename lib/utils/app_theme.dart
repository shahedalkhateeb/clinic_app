import 'package:flutter/material.dart';

class AppColors {
  static bool isDark = false;

  static Color get primary =>
      isDark ? const Color(0xFF5B82D1) : const Color(0xFF30549A);
  static Color get primaryLight =>
      isDark ? const Color(0xFF1E2A3D) : const Color(0xFFE6F0FA);
  static Color get background =>
      isDark ? const Color(0xFF121212) : const Color(0xFFFFFFFF);
  static Color get card =>
      isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF);
  static Color get textDark =>
      isDark ? const Color(0xFFEDEDED) : const Color(0xFF1E1E1E);
  static Color get textGrey =>
      isDark ? const Color(0xFFA3A3A3) : const Color(0xFF8A8A8A);
  static Color get border =>
      isDark ? const Color(0xFF3A3A3A) : const Color(0xFFBDBDBD);
  static Color get chipGrey =>
      isDark ? const Color(0xFF333333) : const Color(0xFFDDDDDD);
  static Color get success => const Color(0xFF5E8F5E);
  static Color get successLight =>
      isDark ? const Color(0xFF1F3321) : const Color(0xFFE6F3E6);
  static Color get danger => const Color(0xFFF44336);
  static Color get dangerLight =>
      isDark ? const Color(0xFF4A2424) : const Color(0xFFF9C6C6);
  static Color get warning => const Color(0xFFE5A93B);
  static Color get star => const Color(0xFFE5A93B);
  static Color get heart => const Color(0xFFF44336);
}

class AppStyles {
  static const String currency = '\$';

  static InputDecoration inputDecoration({
    String? hint,
    Widget? suffix,
    Widget? prefix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.textGrey, fontSize: 13),
      suffixIcon: suffix,
      prefixIcon: prefix,
      isDense: true,
      filled: true,
      fillColor: AppColors.card,
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 1.5),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 1.5),
    );
  }

  static ButtonStyle get primaryButton => ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.primary.withAlpha(110),
        disabledForegroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 50),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      );

  static ButtonStyle get dangerButton => ElevatedButton.styleFrom(
        backgroundColor: AppColors.dangerLight,
        foregroundColor: AppColors.danger,
        minimumSize: const Size(double.infinity, 50),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      );

  static ButtonStyle get lightButton => ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryLight,
        foregroundColor: AppColors.textDark,
        minimumSize: const Size(double.infinity, 46),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      );

  static TextStyle get title => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppColors.textDark,
      );

  static TextStyle get sectionTitle => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      );

  static TextStyle get subtitle => TextStyle(
        fontSize: 12,
        color: AppColors.textGrey,
        height: 1.4,
      );

  static TextStyle get label => TextStyle(
        fontSize: 15,
        color: AppColors.textDark,
      );

  static BoxDecoration get cardDecoration => BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      );

  static BoxDecoration get tileDecoration => BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(10),
      );
}
