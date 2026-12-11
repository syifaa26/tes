import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum QFuelButtonVariant { primary, secondary, outline }

class QFuelButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final QFuelButtonVariant variant;
  final Widget? icon;
  final double? width;

  const QFuelButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.variant = QFuelButtonVariant.primary,
    this.icon,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;

    return ConstrainedBox(
      constraints: BoxConstraints.tightFor(
        width: width ?? double.infinity,
        height: 48.0,
      ),
      child: switch (variant) {
        QFuelButtonVariant.primary => ElevatedButton(
          onPressed: isDisabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.flameOrange,
            foregroundColor: AppColors.surface,
            disabledBackgroundColor: AppColors.flameOrange.withAlpha(128),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            elevation: 0,
          ),
          child: _ButtonContent(
            isLoading: isLoading,
            label: label,
            icon: icon,
            textColor: AppColors.surface,
          ),
        ),
        QFuelButtonVariant.secondary => ElevatedButton(
          onPressed: isDisabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryNavy,
            foregroundColor: AppColors.surface,
            disabledBackgroundColor: AppColors.primaryNavy.withAlpha(128),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            elevation: 0,
          ),
          child: _ButtonContent(
            isLoading: isLoading,
            label: label,
            icon: icon,
            textColor: AppColors.surface,
          ),
        ),
        QFuelButtonVariant.outline => OutlinedButton(
          onPressed: isDisabled ? null : onPressed,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.border, width: 1.0),
            foregroundColor: AppColors.textPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
          child: _ButtonContent(
            isLoading: isLoading,
            label: label,
            icon: icon,
            textColor: AppColors.textPrimary,
          ),
        ),
      },
    );
  }
}

class _ButtonContent extends StatelessWidget {
  final bool isLoading;
  final String label;
  final Widget? icon;
  final Color textColor;

  const _ButtonContent({
    required this.isLoading,
    required this.label,
    this.icon,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return ConstrainedBox(
        constraints: const BoxConstraints.tightFor(height: 20.0, width: 20.0),
        child: CircularProgressIndicator(
          strokeWidth: 2.0,
          valueColor: AlwaysStoppedAnimation<Color>(textColor),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon!,
          const Padding(padding: EdgeInsets.only(right: 8.0)),
          Text(
            label,
            style: AppTypography.labelButton.copyWith(color: textColor),
          ),
        ],
      );
    }

    return Text(
      label,
      style: AppTypography.labelButton.copyWith(color: textColor),
    );
  }
}
