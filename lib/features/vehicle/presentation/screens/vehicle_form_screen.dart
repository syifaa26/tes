import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/plate_validator.dart';
import '../../../../core/widgets/qfuel_button.dart';
import '../../../../core/widgets/qfuel_text_field.dart';
import '../../data/vehicle.dart';
import '../../data/vehicle_repository.dart';
import '../cubit/vehicle_form_cubit.dart';
import '../widgets/vehicle_type_selector.dart';

class VehicleFormScreen extends StatelessWidget {
  const VehicleFormScreen({super.key, this.vehicle});
  final Vehicle? vehicle;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => VehicleFormCubit(context.read<VehicleRepository>()),
    child: _VehicleFormView(vehicle: vehicle),
  );
}

class _VehicleFormView extends StatefulWidget {
  const _VehicleFormView({this.vehicle});
  final Vehicle? vehicle;

  @override
  State<_VehicleFormView> createState() => _VehicleFormViewState();
}

class _VehicleFormViewState extends State<_VehicleFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _plateController;
  late final TextEditingController _nicknameController;
  late String _selectedType;

  @override
  void initState() {
    super.initState();
    _plateController = TextEditingController(text: widget.vehicle?.plateNumber);
    _nicknameController = TextEditingController(text: widget.vehicle?.nickname);
    _selectedType = widget.vehicle?.vehicleType ?? 'car';
  }

  @override
  void dispose() {
    _plateController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<VehicleFormCubit>().save(
      id: widget.vehicle?.id,
      plateNumber: _plateController.text,
      vehicleType: _selectedType,
      nickname: _nicknameController.text,
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<VehicleFormCubit, VehicleFormState>(
    listener: (context, state) {
      if (state.saved) context.pop(true);
    },
    builder: (context, state) => PopScope(
      canPop: !state.saving,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            widget.vehicle == null ? 'Tambah Kendaraan Baru' : 'Ubah Kendaraan',
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AbsorbPointer(
                    absorbing: state.saving,
                    child: Column(
                      children: [
                        QFuelTextField(
                          label: 'Nomor Plat Kendaraan',
                          hintText: 'KT 1234 AB',
                          controller: _plateController,
                          textCapitalization: TextCapitalization.characters,
                          validator: PlateValidator.validate,
                          inputFormatters: [UpperCaseTextFormatter()],
                        ),
                        const Padding(padding: EdgeInsets.only(bottom: 24)),
                        QFuelTextField(
                          label: 'Nama Panggilan (opsional)',
                          controller: _nicknameController,
                        ),
                        const Padding(padding: EdgeInsets.only(bottom: 24)),
                        VehicleTypeSelector(
                          selectedType: _selectedType,
                          onTypeChanged: (type) =>
                              setState(() => _selectedType = type),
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
                  ],
                  const Padding(padding: EdgeInsets.only(bottom: 32)),
                  QFuelButton(
                    label: 'Simpan Kendaraan',
                    isLoading: state.saving,
                    onPressed: _save,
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
