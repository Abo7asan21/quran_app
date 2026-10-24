String formatPrayerTime(DateTime dateTime) {
  final local = dateTime.toLocal();
  final int hour = local.hour;
  final String minute = local.minute.toString().padLeft(2, '0');

  // STRICT RULE:
  // Hour 0 through 11 is ALWAYS Morning -> 'ص'
  // Hour 12 through 23 is ALWAYS Evening -> 'م'
  final String suffix = (hour < 12) ? 'ص' : 'م';

  final int displayHour = (hour % 12 == 0) ? 12 : (hour % 12);
  return '$displayHour:$minute $suffix';
}

class ArabicTimeFormatter {
  static String format(DateTime time) => formatPrayerTime(time);
}
