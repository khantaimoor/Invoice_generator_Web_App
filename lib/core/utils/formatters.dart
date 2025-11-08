import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatDateLong(DateTime date) {
    return DateFormat('MMMM dd, yyyy').format(date);
  }

  static DateTime parseDate(String date) {
    return DateFormat('dd/MM/yyyy').parse(date);
  }
}

class CurrencyFormatter {
  static String formatAmount(double amount, String currencyCode) {
    final symbol = _getCurrencySymbol(currencyCode);
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  static String _getCurrencySymbol(String currencyCode) {
    final code = currencyCode.split(' ')[0];
    switch (code) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'JPY':
        return '¥';
      case 'INR':
        return '₹';
      case 'PKR':
        return 'Rs.';
      case 'AED':
        return 'د.إ';
      case 'SAR':
        return 'ر.س';
      default:
        return code;
    }
  }
}

class InvoiceNumberGenerator {
  static String generate() {
    final now = DateTime.now();
    final year = now.year.toString().substring(2);
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final random =
        (now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0');

    return 'INV-$year$month$day-$random';
  }
}
