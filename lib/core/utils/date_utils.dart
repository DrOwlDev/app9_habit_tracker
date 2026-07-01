import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final _dateKeyFormat = DateFormat('yyyy-MM-dd');

  static String dateKey(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    return _dateKeyFormat.format(local);
  }

  static DateTime fromDateKey(String key) {
    return _dateKeyFormat.parse(key);
  }

  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Monday-based week start (ISO 8601).
  static DateTime weekStart(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    final weekday = local.weekday; // 1=Mon, 7=Sun
    return local.subtract(Duration(days: weekday - 1));
  }

  static DateTime weekEnd(DateTime date) {
    return weekStart(date).add(const Duration(days: 6));
  }

  static int weekdayIndex(DateTime date) {
    return date.weekday - 1; // 0=Mon … 6=Sun
  }

  static String formatDisplayDate(DateTime date) {
    return DateFormat('EEEE, MMM d').format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('MMM d').format(date);
  }
}
