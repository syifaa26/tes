import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/qfuel_button.dart';
import '../../../vehicle/data/vehicle_repository.dart';
import '../../data/fuel_log.dart';
import '../../data/fuel_log_repository.dart';
import '../../data/fuel_log_validation.dart';
import '../cubit/fuel_log_form_cubit.dart';
import '../widgets/fuel_log_fields.dart';

class FuelLogFormScreen extends StatelessWidget {
  const FuelLogFormScreen({super.key, this.log, this.station});
  final FuelLog? log;
  final FuelStationOption? station;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => FuelLogFormCubit(
      context.read<FuelLogRepository>(),
      context.read<VehicleRepository>(),
    )..loadVehicles(),
    child: _FormView(log: log, station: station),
  );
}

class _FormView extends StatefulWidget {
  const _FormView({this.log, this.station});
  final FuelLog? log;
  final FuelStationOption? station;
  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _odometer,
      _liters,
      _cost,
      _station,
      _type,
      _notes;
  late DateTime _date;
  int? _vehicleId;
  String? _stationId;

  @override
  void initState() {
    super.initState();
    final log = widget.log;
    _vehicleId = log?.vehicleId;
    _stationId = log?.stationId ?? widget.station?.id;
    _date = log == null ? DateTime.now() : DateTime.parse(log.filledOn);
    _odometer = TextEditingController(text: log?.odometerKm.toString());
    _liters = TextEditingController(
      text: log == null ? null : FuelLogValidation.literText(log.liters),
    );
    _cost = TextEditingController(text: log?.totalCostRupiah.toString());
    _station = TextEditingController(
      text: log?.stationName ?? widget.station?.name,
    );
    _type = TextEditingController(text: log?.fuelType);
    _notes = TextEditingController(text: log?.notes);
  }

  @override
  void dispose() {
    for (final c in [_odometer, _liters, _cost, _station, _type, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _addVehicle() async {
    final cubit = context.read<FuelLogFormCubit>();
    final previous = cubit.state.vehicles.map((v) => v.id).toSet();
    await context.pushNamed<bool>(AppRouteNames.vehicleAdd);
    if (!mounted) return;
    await cubit.loadVehicles();
    if (!mounted) return;
    final added = cubit.state.vehicles.where((v) => !previous.contains(v.id));
    if (added.isNotEmpty) setState(() => _vehicleId = added.first.id);
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(1),
      lastDate: today,
    );
    if (mounted && selected != null) setState(() => _date = selected);
  }

  void _save() {
    if (!(_key.currentState?.validate() ?? false) || _vehicleId == null) return;
    context.read<FuelLogFormCubit>().save(
      FuelLogInput(
        vehicleId: _vehicleId!,
        filledOn: FuelLogValidation.dateText(_date),
        odometer: _odometer.text,
        liters: _liters.text,
        cost: _cost.text,
        stationId: _stationId,
        stationName: _station.text,
        fuelType: _type.text,
        notes: _notes.text,
      ),
      id: widget.log?.id,
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<FuelLogFormCubit, FuelLogFormState>(
    listener: (context, state) {
      if (state.saved) context.pop(true);
    },
    builder: (context, state) => PopScope(
      canPop: !state.saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.log == null ? 'Catat Pengisian' : 'Ubah Pengisian',
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.loading) const LinearProgressIndicator(),
                  AbsorbPointer(
                    absorbing: state.saving || state.loading,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<int>(
                          key: ValueKey(
                            'vehicle-${state.vehicles.map((v) => v.id).join(',')}-$_vehicleId',
                          ),
                          initialValue:
                              state.vehicles.any((v) => v.id == _vehicleId)
                              ? _vehicleId
                              : null,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Kendaraan',
                          ),
                          items: state.vehicles
                              .map(
                                (v) => DropdownMenuItem(
                                  value: v.id,
                                  child: Text(v.plateNumber),
                                ),
                              )
                              .toList(),
                          onChanged: (id) => setState(() => _vehicleId = id),
                          validator: (id) => id == null
                              ? 'Pilih kendaraan terlebih dahulu'
                              : null,
                        ),
                        TextButton.icon(
                          onPressed: _addVehicle,
                          icon: const Icon(Icons.add),
                          label: Text(
                            state.vehicles.isEmpty
                                ? 'Tambah kendaraan terlebih dahulu'
                                : 'Tambah kendaraan',
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            'Tanggal: ${FuelLogValidation.dateText(_date)}',
                          ),
                        ),
                        const Padding(padding: EdgeInsets.only(bottom: 16)),
                        FuelLogFields(
                          odometer: _odometer,
                          liters: _liters,
                          cost: _cost,
                          station: _station,
                          fuelType: _type,
                          notes: _notes,
                          stations: state.stations,
                          stationId: _stationId,
                          onStation: (id) => setState(() => _stationId = id),
                        ),
                      ],
                    ),
                  ),
                  if (state.error != null) ...[
                    const Padding(padding: EdgeInsets.only(bottom: 16)),
                    Text(
                      state.error!,
                      style: const TextStyle(color: AppColors.statusCritical),
                    ),
                    TextButton(
                      onPressed: state.saving
                          ? null
                          : () =>
                                context.read<FuelLogFormCubit>().loadVehicles(),
                      child: const Text('Muat ulang kendaraan'),
                    ),
                  ],
                  const Padding(padding: EdgeInsets.only(bottom: 24)),
                  QFuelButton(
                    label: 'Simpan Pengisian',
                    isLoading: state.saving,
                    onPressed: state.loading || state.vehicles.isEmpty
                        ? null
                        : _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
