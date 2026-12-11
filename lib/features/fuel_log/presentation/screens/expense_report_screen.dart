import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../vehicle/data/vehicle_repository.dart';
import '../../data/fuel_log_repository.dart';
import '../cubit/fuel_log_cubit.dart';
import '../../data/fuel_log_formatter.dart';
import '../widgets/expense_pie_card.dart';
import '../widgets/expense_trend_card.dart';
import '../widgets/fuel_log_filters.dart';

class ExpenseReportScreen extends StatelessWidget {
  const ExpenseReportScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => FuelLogCubit(
      context.read<FuelLogRepository>(),
      context.read<VehicleRepository>(),
    )..load(),
    child: const _ExpenseReportView(),
  );
}

class _ExpenseReportView extends StatelessWidget {
  const _ExpenseReportView();

  @override
  Widget build(BuildContext context) => BlocBuilder<FuelLogCubit, FuelLogState>(
    builder: (context, state) {
      final cubit = context.read<FuelLogCubit>();
      return Scaffold(
        appBar: AppBar(title: const Text('Laporan pengeluaran')),
        body: RefreshIndicator(
          onRefresh: () => cubit.load(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: FuelLogFilters(
                    state: state,
                    onMonth: (month) => cubit.load(month: month),
                    onVehicle: (id) =>
                        cubit.load(vehicleId: id, changeVehicle: true),
                  ),
                ),
              ),
              const Padding(padding: EdgeInsets.only(bottom: 12)),
              if (state.loading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.error != null) ...[
                Text(state.error!),
                TextButton(
                  onPressed: () => cubit.load(),
                  child: const Text('Coba lagi'),
                ),
              ] else if (state.page.count == 0)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 40,
                          color: AppColors.textMuted,
                        ),
                        Padding(padding: EdgeInsets.only(bottom: 12)),
                        Text(
                          'Belum ada pengeluaran pada periode ini.',
                          textAlign: TextAlign.center,
                        ),
                        Padding(padding: EdgeInsets.only(bottom: 4)),
                        Text(
                          'Tambahkan catatan pengisian untuk melihat laporan.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.primaryNavy,
                        AppColors.primaryNavyLight,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL PENGELUARAN',
                        style: TextStyle(
                          color: Colors.white70,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Padding(padding: EdgeInsets.only(bottom: 8)),
                      Text(
                        FuelLogFormatter.rupiah(state.page.cost),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const Padding(padding: EdgeInsets.only(bottom: 16)),
                      Text(
                        '${state.page.count} pengisian  ·  ${FuelLogFormatter.liters(state.page.liters)} liter',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const Padding(padding: EdgeInsets.only(bottom: 4)),
                      Text(
                        'Rata-rata ${FuelLogFormatter.rupiah((state.page.cost / state.page.count).round())} per pengisian',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const Padding(padding: EdgeInsets.only(bottom: 12)),
                ExpensePieCard(logs: state.page.logs),
                const Padding(padding: EdgeInsets.only(bottom: 12)),
                ExpenseTrendCard(
                  key: ValueKey(
                    '${state.month.year}-${state.month.month}-${state.vehicleId}',
                  ),
                  month: state.month,
                  logs: state.page.logs,
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
