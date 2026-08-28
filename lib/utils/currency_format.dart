import 'package:intl/intl.dart';

class CurrencyFormat {
  static String convertToIdr(dynamic amount, {int decimalDigit = 2}) {
    if (amount == null) return 'Rp. 0,00';
    
    double val = 0;
    if (amount is int) {
      val = amount.toDouble();
    } else if (amount is double) {
      val = amount;
    } else if (amount is String) {
      // Remove any existing non-numeric characters (including dots which act as thousand separators in IDR strings)
      String cleanAmount = amount.replaceAll(RegExp(r'[^0-9]'), '');
      val = double.tryParse(cleanAmount) ?? 0;
    }

    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp. ',
      decimalDigits: decimalDigit,
    );
    
    return formatter.format(val);
  }
}
