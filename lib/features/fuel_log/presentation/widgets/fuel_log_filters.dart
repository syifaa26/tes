import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';
import '../cubit/fuel_log_cubit.dart';

class FuelLogFilters extends StatelessWidget {
  const FuelLogFilters({
    super.key,
    required this.state,
    required this.onMonth,
    required this.onVehicle,
  });
  final FuelLogState state;
  final ValueChanged<DateTime> onMonth;
  final ValueChanged<int?> onVehicle;
  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final month = state.month;
    final busy = state.loading || state.deleting;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Bulan sebelumnya',
              onPressed: busy || month.year == 1 && month.month == 1
                  ? null
                  : () => onMonth(DateTime(month.year, month.month - 1)),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${_months[month.month - 1]} ${month.year}',
                textAlign: TextAlign.center,
                style: AppTypography.headingSmall,
              ),
            ),
            IconButton(
              tooltip: 'Bulan berikutnya',
              onPressed: busy || !month.isBefore(DateTime(now.year, now.month))
                  ? null
                  : () => onMonth(DateTime(month.year, month.month + 1)),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        DropdownButtonFormField<int>(
          key: ValueKey(
            'filter-${state.vehicleId}-${state.vehicles.map((v) => v.id).join(',')}',
          ),
          initialValue: state.vehicleId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Filter kendaraan'),
          items: [
            const DropdownMenuItem<int>(child: Text('Semua kendaraan')),
            ...state.vehicles.map(
              (v) => DropdownMenuItem(value: v.id, child: Text(v.plateNumber)),
            ),
          ],
          onChanged: busy ? null : onVehicle,
        ),
      ],
    );
  }
}
