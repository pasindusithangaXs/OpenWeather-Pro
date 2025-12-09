import 'package:intl/intl.dart';

class AppDateUtils {
  // Format date to readable string
  static String formatDate(DateTime date, {String format = 'EEEE, MMMM d'}) {
    return DateFormat(format).format(date);
  }
  
  // Format time
  static String formatTime(DateTime date, {String format = 'h:mm a'}) {
    return DateFormat(format).format(date);
  }
  
  // Format date and time
  static String formatDateTime(DateTime date) {
    return DateFormat('MMM d, y • h:mm a').format(date);
  }
  
  // Get day name
  static String getDayName(DateTime date) {
    return DateFormat('EEEE').format(date);
  }
  
  // Get short day name
  static String getShortDayName(DateTime date) {
    return DateFormat('EEE').format(date);
  }
  
  // Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
           date.month == now.month &&
           date.day == now.day;
  }
  
  // Check if date is tomorrow
  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year &&
           date.month == tomorrow.month &&
           date.day == tomorrow.day;
  }
  
  // Get relative time string
  static String getRelativeTime(DateTime date) {
    if (isToday(date)) {
      return 'Today';
    } else if (isTomorrow(date)) {
      return 'Tomorrow';
    } else {
      return formatDate(date, format: 'EEE, MMM d');
    }
  }
  
  // Convert Unix timestamp to DateTime
  static DateTime fromUnix(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
  }
  
  // Convert DateTime to Unix timestamp
  static int toUnix(DateTime date) {
    return date.millisecondsSinceEpoch ~/ 1000;
  }
  
  // Get time of day (Morning, Afternoon, Evening, Night)
  static String getTimeOfDay(DateTime date) {
    final hour = date.hour;
    if (hour >= 5 && hour < 12) {
      return 'Morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Evening';
    } else {
      return 'Night';
    }
  }
  
  // Format date as MM/dd
  static String formatDateShort(DateTime date) {
    return DateFormat('MM/dd').format(date);
  }
}

