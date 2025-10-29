import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(dynamic amount) {
    if (amount == null) return '0 FCFA';
    
    final value = amount is String ? double.tryParse(amount) ?? 0 : amount.toDouble();
    final formatter = NumberFormat('#,##0', 'fr_FR');
    return '${formatter.format(value)} FCFA';
  }

  static String formatWithoutCurrency(dynamic amount) {
    if (amount == null) return '0';
    
    final value = amount is String ? double.tryParse(amount) ?? 0 : amount.toDouble();
    final formatter = NumberFormat('#,##0', 'fr_FR');
    return formatter.format(value);
  }
}