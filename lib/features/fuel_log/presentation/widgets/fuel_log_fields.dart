import 'package:flutter/material.dart';
import '../../../../core/widgets/qfuel_text_field.dart';
import '../../data/fuel_log.dart';
import '../../data/fuel_log_validation.dart';

class FuelLogFields extends StatelessWidget {
  const FuelLogFields({
    super.key,
    required this.odometer,
    required this.liters,
    required this.cost,
    required this.station,
    required this.fuelType,
    required this.notes,
    required this.stations,
    required this.stationId,
    required this.onStation,
  });
  final TextEditingController odometer, liters, cost, station, fuelType, notes;
  final List<FuelStationOption> stations;
  final String? stationId;
  final ValueChanged<String?> onStation;

  String? _validate(String? text, void Function(String) parse) {
    try {
      parse(text ?? '');
      return null;
    } on FuelLogException catch (error) {
      return error.message;
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      QFuelTextField(
        label: 'Odometer (km)',
        controller: odometer,
        keyboardType: TextInputType.number,
        validator: (v) => _validate(
          v,
          (s) => FuelLogValidation.integer(s, 'Odometer', zeroAllowed: true),
        ),
      ),
      const Padding(padding: EdgeInsets.only(bottom: 16)),
      QFuelTextField(
        label: 'Liter',
        hintText: 'Contoh: 3,5',
        controller: liters,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (v) => _validate(v, FuelLogValidation.liters),
      ),
      const Padding(padding: EdgeInsets.only(bottom: 4)),
      const Text('Gunakan koma untuk desimal, tanpa pemisah ribuan.'),
      const Padding(padding: EdgeInsets.only(bottom: 16)),
      QFuelTextField(
        label: 'Pembayaran (Rp)',
        hintText: 'Contoh: 35000 atau 35.000',
        controller: cost,
        keyboardType: TextInputType.number,
        validator: (v) =>
            _validate(v, (s) => FuelLogValidation.integer(s, 'Pembayaran')),
      ),
      const Padding(padding: EdgeInsets.only(bottom: 16)),
      if (stations.isNotEmpty) ...[
        DropdownButtonFormField<String>(
          key: ValueKey('station-$stationId'),
          initialValue: stations.any((s) => s.id == stationId)
              ? stationId
              : null,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'SPBU dari katalog (opsional)',
          ),
          items: [
            const DropdownMenuItem<String>(
              child: Text('Tanpa pilihan / isi manual'),
            ),
            ...stations.map(
              (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
            ),
          ],
          onChanged: (id) {
            if (id != null) {
              station.text = stations.firstWhere((s) => s.id == id).name;
            }
            onStation(id);
          },
        ),
        const Padding(padding: EdgeInsets.only(bottom: 16)),
      ],
      QFuelTextField(
        label: 'Nama SPBU (opsional)',
        controller: station,
        onChanged: (_) {
          if (stationId != null) onStation(null);
        },
      ),
      const Padding(padding: EdgeInsets.only(bottom: 16)),
      QFuelTextField(label: 'Jenis BBM (opsional)', controller: fuelType),
      const Padding(padding: EdgeInsets.only(bottom: 16)),
      QFuelTextField(
        label: 'Catatan (opsional)',
        controller: notes,
        maxLines: 3,
      ),
    ],
  );
}
