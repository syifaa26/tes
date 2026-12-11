import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/fuel_log.dart';
import '../../data/fuel_log_formatter.dart';

class FuelLogCard extends StatelessWidget {
  const FuelLogCard({super.key, required this.log, this.onEdit, this.onDelete});
  final FuelLog log;
  final VoidCallback? onEdit, onDelete;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${log.filledOn} · ${log.plateNumber}',
            style: AppTypography.headingSmall,
          ),
          const Padding(padding: EdgeInsets.only(bottom: 8)),
          Text(
            '${FuelLogFormatter.rupiah(log.totalCostRupiah)} · ${FuelLogFormatter.liters(log.liters)} liter',
          ),
          Text(
            'Odometer: ${NumberFormat.decimalPattern('id_ID').format(log.odometerKm)} km',
          ),
          if (log.stationName != null) Text(log.stationName!),
          if (log.fuelType != null) Text('BBM: ${log.fuelType}'),
          if (log.notes != null) Text(log.notes!),
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onEdit,
                style: TextButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: Colors.black)),),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Ubah'),
              ),
              TextButton.icon(
                onPressed: onDelete,
                                style: TextButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: Colors.black)),),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
