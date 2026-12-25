/// A calendar month, such as December 2026.
class Month implements Comparable<Month> {
  const Month(int year, int month) : ordinal = year * 12 + month - 1;

  const Month.fromOrdinal(this.ordinal);

  Month.of(DateTime date) : this(date.year, date.month);

  /// Reads a saved [id] such as 202612.
  const Month.fromId(int id) : this(id ~/ 100, id % 100);

  static const first = Month(2000, 1);
  static const last = Month(2099, 12);

  static const _names = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];

  /// Months counted from year 0, so neighbouring months differ by one.
  final int ordinal;

  int get year => ordinal ~/ 12;
  int get month => ordinal % 12 + 1;
  int get id => year * 100 + month;

  String get name => _names[month - 1];
  String get short => name.substring(0, 3);
  String get label => '$name $year';

  /// Whether the app offers this month at all.
  bool get isAllowed => ordinal >= first.ordinal && ordinal <= last.ordinal;

  Month operator +(int months) => Month.fromOrdinal(ordinal + months);

  @override
  int compareTo(Month other) => ordinal.compareTo(other.ordinal);

  @override
  bool operator ==(Object other) => other is Month && other.ordinal == ordinal;

  @override
  int get hashCode => ordinal;

  @override
  String toString() => label;
}

/// For example "Fri, 25 December", or "Fri, 25 Dec" when [short].
String formatDay(DateTime date, {bool short = false}) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final month = Month.of(date);
  return '${days[date.weekday - 1]}, ${date.day} '
      '${short ? month.short : month.name}';
}

/// A day as one number that can be saved, for example 20261225.
int dayId(DateTime day) => day.year * 10000 + day.month * 100 + day.day;

/// Reads a saved [dayId].
DateTime dayFromId(int id) => DateTime(id ~/ 10000, id ~/ 100 % 100, id % 100);

/// Short enough for a button, for example "Today", "Yesterday", "12 Dec" or
/// "12 Dec 2025".
String shortDay(DateTime day, DateTime today) {
  if (day == today) return 'Today';
  if (day == DateTime(today.year, today.month, today.day - 1)) {
    return 'Yesterday';
  }
  final year = day.year == today.year ? '' : ' ${day.year}';
  return '${day.day} ${Month.of(day).short}$year';
}
