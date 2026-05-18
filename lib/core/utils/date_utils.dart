import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatDate(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);

  static String formatTime(DateTime dt) => DateFormat('HH:mm:ss').format(dt);

  static String formatDisplay(DateTime dt) =>
      DateFormat('MMM d, yyyy • h:mm a').format(dt);

  static DateTime startOfDay(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  static DateTime endOfDay(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day, 23, 59, 59, 999);
}
