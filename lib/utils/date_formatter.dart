import 'app_strings.dart';

class DateFormatter {
  static const List<String> _daysEn = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday',
  ];
  static const List<String> _daysAr = [
    'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس',
    'الجمعة', 'السبت', 'الأحد',
  ];
  static const List<String> _monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const List<String> _monthsAr = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  static bool get _ar => AppStrings.isArabic;

  static String toDbFormat(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String dayName(DateTime date) =>
      (_ar ? _daysAr : _daysEn)[date.weekday - 1];

  static String monthName(DateTime date) =>
      (_ar ? _monthsAr : _monthsEn)[date.month - 1];

  static String displayDate(String dbDate) {
    final date = DateTime.parse(dbDate);
    return '${dayName(date)}, ${monthName(date)} ${date.day}';
  }

  static String fullDate(String dbDate) {
    final date = DateTime.parse(dbDate);
    return '${date.day} ${monthName(date)} ${date.year}';
  }

  static String displayTime(String dbTime) {
    final parts = dbTime.split(':');
    final hour = int.parse(parts[0]);
    final period = hour >= 12 ? (_ar ? 'م' : 'PM') : (_ar ? 'ص' : 'AM');
    var hour12 = hour % 12;
    if (hour12 == 0) hour12 = 12;
    return '$hour12:${parts[1]} $period';
  }

  static String shortTime(String dbTime) {
    final parts = dbTime.split(':');
    var hour12 = int.parse(parts[0]) % 12;
    if (hour12 == 0) hour12 = 12;
    return '$hour12:${parts[1]}';
  }

  static String displayDateTime(String dbDate, String dbTime) {
    return '${displayDate(dbDate)} - ${displayTime(dbTime)}';
  }

  static String messageTime(String iso) {
    final date = DateTime.parse(iso);
    final now = DateTime.now();
    final time =
        displayTime('${date.hour}:${date.minute.toString().padLeft(2, '0')}');
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return time;
    }
    return '${date.day} ${monthName(date)}';
  }
}
