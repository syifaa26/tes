import 'package:intl/intl.dart';
import 'fuel_log_validation.dart';

abstract final class FuelLogFormatter {
  static String rupiah(int value) => NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  ).format(value);

  static String liters(double value) {
    final text = FuelLogValidation.literText(value);
    return text.endsWith(',0') ? text.substring(0, text.length - 2) : text;
  }
}
