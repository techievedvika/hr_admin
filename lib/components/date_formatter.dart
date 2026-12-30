import 'package:intl/intl.dart';

class DateFormatterHelper {
  static String formatToYMD(String date) {
    if (date.isEmpty) return "";

    try {
      DateTime parsed = DateFormat("d/M/yyyy").parse(date);
      return DateFormat("yyyy-MM-dd").format(parsed);
    } catch (e) {
      print("Date Format Error: $e");
      return date;
    }
  }
}
