import 'fuel_log.dart';

abstract final class FuelLogValidation {
  static String literText(double number) {
    final text = number.toString();
    if (!text.contains('e')) return text.replaceAll('.', ',');
    final parts = text.split('e');
    final digits = parts.first.replaceAll('.', '');
    final point =
        (parts.first.contains('.')
            ? parts.first.indexOf('.')
            : parts.first.length) +
        int.parse(parts.last);
    if (point <= 0) return '0,${'0' * -point}$digits';
    if (point >= digits.length) {
      return '$digits${'0' * (point - digits.length)}';
    }
    return '${digits.substring(0, point)},${digits.substring(point)}';
  }

  static int integer(String text, String label, {bool zeroAllowed = false}) {
    final value = text.trim();
    final valid =
        RegExp(r'^\d+$').hasMatch(value) ||
        RegExp(r'^[1-9]\d{0,2}(\.\d{3})+$').hasMatch(value);
    final number = valid ? int.tryParse(value.replaceAll('.', '')) : null;
    if (number == null ||
        number < (zeroAllowed ? 0 : 1) ||
        number > 9007199254740991) {
      throw FuelLogException(
        '$label harus berupa bilangan bulat ${zeroAllowed ? 'minimal 0' : 'lebih dari 0'}',
      );
    }
    return number;
  }

  static double liters(String text) {
    final value = text.trim();
    final number = RegExp(r'^\d+(,\d+)?$').hasMatch(value)
        ? double.tryParse(value.replaceAll(',', '.'))
        : null;
    if (number == null ||
        !number.isFinite ||
        number <= 0 ||
        number >= 1.7976931348623157e308) {
      throw const FuelLogException(
        'Liter harus lebih dari 0; gunakan koma untuk desimal',
      );
    }
    return number;
  }

  static void date(String value, DateTime now) {
    final parsed = DateTime.tryParse(value);
    final today = DateTime(now.year, now.month, now.day);
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) ||
        parsed == null ||
        parsed.year < 1 ||
        dateText(parsed) != value ||
        parsed.isAfter(today)) {
      throw const FuelLogException(
        'Tanggal pengisian tidak valid atau melewati hari ini',
      );
    }
  }

  static String dateText(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
