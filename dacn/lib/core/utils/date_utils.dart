import 'package:intl/intl.dart';

class DateUtilsHelper {
  const DateUtilsHelper._();

  static final DateFormat _dayFormatter = DateFormat('yyyy-MM-dd');

  /// Normalizes any ISO-8601-ish string into `yyyy-MM-dd`.
  static String normalizeDateString(String value) {
    if (value.isEmpty) return value;
    try {
      final parsed = DateTime.parse(value).toLocal();
      return _dayFormatter.format(parsed);
    } catch (_) {
      return value.contains('T') ? value.split('T').first : value;
    }
  }

  /// Returns true if [value] represents the same day as [date].
  static bool isSameDay(String value, DateTime date) {
    final normalizedValue = normalizeDateString(value);
    final normalizedDate = _dayFormatter.format(date);
    return normalizedValue == normalizedDate;
  }
}

