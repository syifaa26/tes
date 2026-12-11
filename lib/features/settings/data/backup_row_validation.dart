import '../../../core/utils/plate_validator.dart';
import '../../fuel_log/data/fuel_log.dart';
import '../../fuel_log/data/fuel_log_validation.dart';
import 'backup_document.dart';

abstract final class BackupRowValidation {
  static void fail(String message) => throw BackupException(message);
  static Map<String, Object?> row(Object? value, Set<String> allowed) {
    if (value is! Map<String, dynamic> ||
        value.keys.any((key) => !allowed.contains(key))) {
      fail('Kolom cadangan tidak valid atau tidak didukung.');
    }
    return Map<String, Object?>.from(value as Map);
  }

  static int integer(Object? value, {bool zero = false}) {
    if (value is! int || value < (zero ? 0 : 1) || value > 9007199254740991) {
      fail('ID, odometer atau pembayaran tidak valid.');
    }
    return value as int;
  }

  static String text(Object? value, {bool empty = false}) {
    if (value is! String || (!empty && value.trim().isEmpty)) {
      fail('Teks cadangan tidak valid.');
    }
    return value as String;
  }

  static String? optional(Object? value) =>
      value == null ? null : text(value, empty: true);
  static DateTime timestamp(Object? value) {
    final textValue = text(value);
    final date = DateTime.tryParse(textValue);
    if (!RegExp(
          r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{1,6})?Z$',
        ).hasMatch(textValue) ||
        date == null ||
        date.year < 1 ||
        date.year > 9999 ||
        FuelLogValidation.dateText(date) != textValue.substring(0, 10) ||
        date.hour != int.parse(textValue.substring(11, 13)) ||
        date.minute != int.parse(textValue.substring(14, 16)) ||
        date.second != int.parse(textValue.substring(17, 19))) {
      fail('Waktu audit cadangan harus berupa tanggal UTC yang valid.');
    }
    return date!;
  }

  static void audit(Map<String, Object?> value) {
    if (timestamp(
      value['updated_at'],
    ).isBefore(timestamp(value['created_at']))) {
      fail('Waktu perubahan mendahului waktu pembuatan.');
    }
  }

  static Map<String, Object?> vehicle(Object? value) {
    final result = row(value, {
      'id',
      'plate_number',
      'vehicle_type',
      'nickname',
      'created_at',
      'updated_at',
    });
    integer(result['id']);
    final plate = PlateValidator.normalize(text(result['plate_number']));
    if (!PlateValidator.isValid(plate) ||
        !['car', 'motorcycle'].contains(result['vehicle_type'])) {
      fail('Plat atau tipe kendaraan dalam cadangan tidak valid.');
    }
    result['plate_number'] = plate;
    result['nickname'] = optional(result['nickname']);
    audit(result);
    return result;
  }

  static Map<String, Object?> log(Object? value, DateTime now) {
    final result = row(value, {
      'id',
      'vehicle_id',
      'station_id',
      'station_name',
      'filled_on',
      'odometer_km',
      'liters',
      'total_cost_rupiah',
      'fuel_type',
      'notes',
      'created_at',
      'updated_at',
    });
    integer(result['id']);
    integer(result['vehicle_id']);
    integer(result['odometer_km'], zero: true);
    integer(result['total_cost_rupiah']);
    final liters = result['liters'];
    if (liters is! num ||
        !liters.isFinite ||
        liters <= 0 ||
        liters >= 1.7976931348623157e308) {
      fail('Volume liter dalam cadangan tidak valid.');
    }
    try {
      FuelLogValidation.date(text(result['filled_on']), now);
    } on FuelLogException {
      fail('Tanggal pengisian cadangan tidak valid atau melewati hari ini.');
    }
    for (final field in ['station_id', 'station_name', 'fuel_type', 'notes']) {
      result[field] = optional(result[field]);
    }
    if (result['station_id'] == '') fail('Referensi SPBU kosong tidak valid.');
    audit(result);
    return result;
  }

  static Map<String, Object?> favorite(Object? value) {
    final result = row(value, {'station_id', 'created_at'});
    text(result['station_id']);
    timestamp(result['created_at']);
    return result;
  }
}
