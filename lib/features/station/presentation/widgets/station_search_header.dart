import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/qfuel_text_field.dart';

class StationSearchHeader extends StatelessWidget {
  const StationSearchHeader({
    super.key,
    required this.controller,
    required this.onChanged,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.primaryNavy, AppColors.primaryNavyLight],
      ),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TEMUKAN SPBU',
          style: TextStyle(
            color: AppColors.secondaryTeal,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            fontSize: 11,
          ),
        ),
        const Padding(padding: EdgeInsets.only(bottom: 6)),
        Text(
          'Mau isi di mana?',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Padding(padding: EdgeInsets.only(bottom: 5)),
        const Text(
          'Cari SPBU terdekat otomatis di sekitarmu',
          style: TextStyle(color: Colors.white70),
        ),
        const Padding(padding: EdgeInsets.only(bottom: 16)),
        QFuelTextField(
          controller: controller,
          hintText: 'Cari nama, kode atau alamat SPBU',
          prefixIcon: const Icon(Icons.search),
          onChanged: onChanged,
          suffixIcon: IconButton(
            tooltip: 'Hapus pencarian',
            onPressed: () {
              controller.clear();
              onChanged('');
            },
            icon: const Icon(Icons.clear),
          ),
        ),
      ],
    ),
  );
}
