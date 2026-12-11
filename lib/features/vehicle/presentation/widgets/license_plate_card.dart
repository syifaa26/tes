import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class LicensePlateCard extends StatelessWidget {
  final String plateNumber;
  final String vehicleType;
  final String? nickname;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const LicensePlateCard({
    super.key,
    required this.plateNumber,
    required this.vehicleType,
    this.nickname,
    this.onEdit,
    this.onDelete,
  });

  bool get _isCar => vehicleType.toLowerCase() == 'car';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryNavy,
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: AppColors.surface, width: 2.0),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryNavy.withValues(alpha: 0.25),
                    offset: const Offset(0, 2),
                    blurRadius: 4.0,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_PlateRivet(), _PlateRivet()],
                  ),
                  const Padding(padding: EdgeInsets.only(bottom: 8.0)),
                  Text(
                    plateNumber,
                    style: AppTypography.monoPlateNumber.copyWith(
                      color: AppColors.surface,
                      fontSize: 22.0,
                      letterSpacing: 3.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Padding(padding: EdgeInsets.only(bottom: 8.0)),
                  Text(
                    nickname ?? (_isCar ? 'Mobil' : 'Sepeda Motor'),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 11.0,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1.0),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                Icon(
                  _isCar
                      ? Icons.directions_car_rounded
                      : Icons.two_wheeler_rounded,
                  size: 20.0,
                  color: AppColors.secondaryTeal,
                ),
                const Padding(padding: EdgeInsets.only(right: 8.0)),
                Text(
                  _isCar ? 'Mobil' : 'Sepeda Motor',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                if (onEdit != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20.0),
                    color: AppColors.textSecondary,
                    onPressed: onEdit,
                    tooltip: 'Ubah Kendaraan',
                  ),
                if (onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20.0),
                    color: AppColors.statusCritical,
                    onPressed: onDelete,
                    tooltip: 'Hapus Kendaraan',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlateRivet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6.0,
      height: 6.0,
      decoration: const BoxDecoration(
        color: AppColors.border,
        shape: BoxShape.circle,
      ),
    );
  }
}
