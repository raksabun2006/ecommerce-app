import 'package:intl/intl.dart';
import 'api_config.dart';

class CurrencyFormatter {
  static final NumberFormat _usdFmt = NumberFormat('#,##0.00', 'en_US');
  static final NumberFormat _khrFmt = NumberFormat('#,##0', 'en_US');

  static String usd(double amount) => '\$${_usdFmt.format(amount)}';
  static String formatUsd(double amount) => usd(amount);

  static String khr(double usdAmount) {
    final riel = ((usdAmount * ApiConfig.khrRate) / 100).round() * 100;
    return '${_khrFmt.format(riel)}៛';
  }

  static String dual(double usdAmount) => '${usd(usdAmount)} • ${khr(usdAmount)}';
}
