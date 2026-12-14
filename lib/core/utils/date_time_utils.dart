import 'package:get/get.dart';
import 'package:intl/intl.dart';

abstract class DateTimeUtils {
  static String get _localeCode {
    final code = Get.locale?.toString() ?? 'en_US';
    return DateFormat.localeExists(code) ? code : 'en_US';
  }

  static String formatDate(DateTime date, {String pattern = 'dd MMM yyyy'}) {
    return DateFormat(pattern, _localeCode).format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('hh:mm a', _localeCode).format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a', _localeCode).format(date);
  }

  static String formatCurrency(num amount, {String symbol = '₹'}) {
    final formatter = NumberFormat.currency(
      locale: _localeCode,
      symbol: symbol,
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    );
    return formatter.format(amount);
  }

  static String formatDurationMinutes(int minutes) {
    if (minutes < 60) return '$minutes min';
    final hrs = minutes ~/ 60;
    final rem = minutes % 60;
    return rem == 0 ? '${hrs}h' : '${hrs}h ${rem}m';
  }
}
