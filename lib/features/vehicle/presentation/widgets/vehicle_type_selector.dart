import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class VehicleTypeSelector extends StatelessWidget {
  final String selectedType;
  final ValueChanged<String> onTypeChanged;

  const VehicleTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tipe Kendaraan',
          style: AppTypography.headingSmall.copyWith(
            fontSize: 14.0,
            color: AppColors.textPrimary,
          ),
        ),
        const Padding(padding: EdgeInsets.only(bottom: 8.0)),
        Row(
          children: [
            Expanded(
              child: _TypeOptionCard(
                label: 'Mobil',
                icon: Icons.directions_car_rounded,
                isSelected: selectedType == 'car',
                onTap: () => onTypeChanged('car'),
              ),
            ),
            const Padding(padding: EdgeInsets.only(right: 12.0)),
            Expanded(
              child: _TypeOptionCard(
                label: 'Sepeda Motor',
                icon: Icons.two_wheeler_rounded,
                isSelected: selectedType == 'motorcycle',
                onTap: () => onTypeChanged('motorcycle'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TypeOptionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeOptionCard({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected ? AppColors.secondaryTeal : AppColors.border;
    final backgroundColor = isSelected
        ? AppColors.secondaryTeal.withAlpha(20)
        : AppColors.surface;
    final contentColor = isSelected
        ? AppColors.secondaryTeal
        : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: borderColor, width: isSelected ? 2.0 : 1.0),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28.0, color: contentColor),
            const Padding(padding: EdgeInsets.only(bottom: 8.0)),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
