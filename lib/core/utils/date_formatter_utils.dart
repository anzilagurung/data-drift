import 'package:intl/intl.dart';

class DateFormatterUtils {
  static String formatDateFromString(String stringDate) {
    final date = DateTime.tryParse(stringDate) ?? DateTime.now();
    final formatter = DateFormat('MMMM d, y');
    return formatter.format(date);
  }
}
