import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/station.dart';

class StationCard extends StatelessWidget {
  const StationCard({
    super.key,
    required this.station,
    required this.onTap,
    this.distance,
    this.onFavorite,
  });
  final Station station;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final double? distance;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.secondaryTeal.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.local_gas_station_rounded,
                color: AppColors.secondaryTeal,
              ),
            ),
            const Padding(padding: EdgeInsets.only(right: 12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    station.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (station.code != null) ...[
                    const Padding(padding: EdgeInsets.only(bottom: 3)),
                    Text(
                      station.code!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const Padding(padding: EdgeInsets.only(bottom: 6)),
                  Text(
                    station.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  if (distance != null) ...[
                    const Padding(padding: EdgeInsets.only(bottom: 10)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryTeal.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${NumberFormat('0.00', 'id_ID').format(distance)} km · garis lurus',
                        style: const TextStyle(
                          color: AppColors.primaryNavy,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: station.favorite
                  ? 'Hapus dari favorit'
                  : 'Tambah ke favorit',
              onPressed: onFavorite,
              icon: Icon(
                station.favorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: station.favorite
                    ? AppColors.statusCritical
                    : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
