import 'package:intl/intl.dart';

extension DateTimeExtensions on DateTime {
  String get formattedDate => DateFormat('MMM d, yyyy').format(this);

  String get formattedDateTime => DateFormat('MMM d, yyyy • h:mm a').format(this);

  String get formattedTime => DateFormat('h:mm a').format(this);

  bool get isOverdue => isBefore(DateTime.now()) && !isToday;

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  String get relativeLabel {
    if (isToday) return 'Today';
    if (isTomorrow) return 'Tomorrow';
    return formattedDate;
  }
}
