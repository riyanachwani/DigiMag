/// Formats article publication times for display.
class DateText {
  DateText._();

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// `13 Dec 2026`, or an empty string when [date] is null.
  static String short(DateTime? date) {
    if (date == null) return '';
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  /// `Sunday, 13 Dec 2026`, used for the masthead date line.
  static String long(DateTime date) =>
      '${_weekdays[date.weekday - 1]}, ${short(date)}';

  /// `Just now`, `25m ago`, `3h ago`, `Yesterday`, or the short date.
  static String relative(DateTime? date, {DateTime? now}) {
    if (date == null) return '';
    final current = now ?? DateTime.now();
    final diff = current.difference(date);
    if (diff.isNegative || diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return short(date);
  }
}
