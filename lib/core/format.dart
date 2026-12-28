const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];

String greeting(DateTime now) => switch (now.hour) {
  < 5 => 'Still up?',
  < 12 => 'Good morning',
  < 17 => 'Good afternoon',
  _ => 'Good evening',
};

/// "Today", "Yesterday", "9 March" or "9 March 2025".
String friendlyDate(String iso, DateTime now) {
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return '';
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  final date = '${d.day} ${_months[d.month - 1]}';
  return d.year == now.year ? date : '$date ${d.year}';
}

/// "today", "tomorrow" or "in 5 days".
String daysAhead(DateTime day, DateTime now) {
  final days = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  if (days <= 0) return 'today';
  return days == 1 ? 'tomorrow' : 'in $days days';
}

/// "45 min", "2 h" or "8 h 50 min".
String duration(int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  if (h == 0) return '$m min';
  return m == 0 ? '$h h' : '$h h $m min';
}

/// Rounded, for estimates: "25 min" or "9 hours".
String roughDuration(int minutes) {
  if (minutes < 60) return '$minutes min';
  final h = (minutes / 60).round();
  return h == 1 ? '1 hour' : '$h hours';
}

String count(int n, String noun, [String? plural]) =>
    '$n ${n == 1 ? noun : plural ?? '${noun}s'}';

String yearLabel(int year) => year < 1000 ? 'c. $year CE' : '$year';
