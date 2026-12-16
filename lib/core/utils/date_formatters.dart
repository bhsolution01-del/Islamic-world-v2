/// Small, dependency-free date/time formatters.
///
/// The app deliberately avoids pulling in a localisation package for Part 0;
/// these helpers format Gregorian dates for display. A dedicated, localisable
/// Islamic-calendar formatter will arrive with the prayer feature.
abstract final class DateFormatters {
  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// e.g. "Friday, 4 October 2026".
  static String fullDate(DateTime date) {
    return '${_weekdays[date.weekday - 1]}, ${date.day} '
        '${_months[date.month - 1]} ${date.year}';
  }

  /// e.g. "4 October 2026".
  static String shortDate(DateTime date) {
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  /// e.g. "6:05 PM".
  static String clock(DateTime time) {
    final int hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final String minute = time.minute.toString().padLeft(2, '0');
    final String period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }
}
