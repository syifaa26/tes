import 'package:flutter/services.dart';

abstract final class PlateValidator {
  // Regex plat nomor standar Indonesia (contoh: KT 1234 AB, B 123 CDE)
  static final RegExp _plateRegex = RegExp(
    r'^[A-Z]{1,2}\s\d{1,4}\s[A-Z]{1,3}$',
  );

  static String normalize(String value) =>
      value.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');

  static bool isValid(String plate) {
    return _plateRegex.hasMatch(normalize(plate));
  }

  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Plat nomor tidak boleh kosong';
    }

    final formatted = normalize(value);
    if (!_plateRegex.hasMatch(formatted)) {
      return 'Format tidak valid (contoh: KT 1234 AB)';
    }

    return null;
  }
}

// Formatter otomatis mengubah input menjadi huruf kapital
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
