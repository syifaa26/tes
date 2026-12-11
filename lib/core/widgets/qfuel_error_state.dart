import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'qfuel_button.dart';

class QFuelErrorState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  const QFuelErrorState({
    super.key,
    this.title = 'Terjadi Kesalahan',
    required this.message,
    this.onRetry,
    this.retryLabel = 'Coba Lagi',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.0,
              height: 80.0,
              decoration: BoxDecoration(
                color: AppColors.statusCritical.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 40.0,
                color: AppColors.statusCritical,
              ),
            ),
            const Padding(padding: EdgeInsets.only(bottom: 16.0)),
            Text(
              title,
              style: AppTypography.headingMedium,
              textAlign: TextAlign.center,
            ),
            const Padding(padding: EdgeInsets.only(bottom: 8.0)),
            Text(
              message,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const Padding(padding: EdgeInsets.only(bottom: 24.0)),
              QFuelButton(
                label: retryLabel,
                onPressed: onRetry,
                width: 160.0,
                variant: QFuelButtonVariant.secondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
