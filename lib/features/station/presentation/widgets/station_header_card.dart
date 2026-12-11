import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class StationHeaderCard extends StatelessWidget {
  final String name;
  final String code;
  final String address;

  const StationHeaderCard({
    super.key,
    required this.name,
    required this.code,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryNavy, AppColors.primaryNavyLight],
        ),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.secondaryTeal.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_gas_station_rounded,
              color: AppColors.secondaryTeal,
            ),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 16)),
          Text(
            code,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.secondaryTeal,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 4.0)),
          Text(
            name,
            style: AppTypography.headingMedium.copyWith(
              color: AppColors.surface,
            ),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 8.0)),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16.0,
                color: AppColors.surface,
              ),
              const Padding(padding: EdgeInsets.only(right: 4.0)),
              Expanded(
                child: Text(
                  address,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.surface.withAlpha(200),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
