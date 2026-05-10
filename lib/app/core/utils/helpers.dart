import 'package:intl/intl.dart';

class Helpers {
  static String formatDate(DateTime date) =>
      DateFormat('dd MMM yyyy').format(date);

  static String formatDateShort(DateTime date) =>
      DateFormat('dd MMM').format(date);

  static String formatCurrency(double amount) =>
      NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(amount);

  static String formatCurrencyUSD(double amount) =>
      NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(amount);

  static int daysBetween(DateTime from, DateTime to) =>
      to.difference(from).inDays;

  static String tripDuration(DateTime start, DateTime end) {
    final days = daysBetween(start, end);
    return '$days ${days == 1 ? "day" : "days"}';
  }

  static double budgetPercentage(double spent, double budget) {
    if (budget <= 0) return 0;
    return (spent / budget).clamp(0.0, 1.0);
  }
}
