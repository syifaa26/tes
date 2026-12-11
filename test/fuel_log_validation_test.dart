import 'package:flutter_test/flutter_test.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log_validation.dart';

void main() {
  test(
    'parser Indonesia menolak angka ambigu, tidak finite dan pecahan rupiah',
    () {
      expect(FuelLogValidation.liters('2,3456789'), 2.3456789);
      for (final number in [0.0000001, 1e20, 3.123456789]) {
        expect(
          FuelLogValidation.liters(FuelLogValidation.literText(number)),
          number,
        );
      }
      expect(FuelLogValidation.integer('1.250.000', 'Biaya'), 1250000);
      for (final value in [
        '1.000',
        '3.5',
        'NaN',
        'Infinity',
        '0',
        '-1',
        '1,2,3',
        '',
      ]) {
        expect(
          () => FuelLogValidation.liters(value),
          throwsA(isA<FuelLogException>()),
        );
      }
      for (final value in [
        '12.34',
        '5,5',
        '1e4',
        '-1',
        '0',
        '999999999999999999999',
      ]) {
        expect(
          () => FuelLogValidation.integer(value, 'Biaya'),
          throwsA(isA<FuelLogException>()),
        );
      }
    },
  );
}
