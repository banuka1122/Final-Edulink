import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

// ============================================================
// CUSTOM BUTTON WIDGET
// Reusable button used across all screens.
// Supports: primary, secondary, and outline variants.
// Has built-in loading state with spinner.
//
// VIVA POINT: "I created reusable widgets to avoid duplicating
// UI code. Every button in the app uses this one widget."
//
// Usage:
//   CustomButton(label: 'Sign in', onPressed: () {})
//   CustomButton(label: 'Cancel', variant: ButtonVariant.outline)
//   CustomButton(label: 'Loading', isLoading: true)
// ============================================================

enum ButtonVariant { primary, secondary, outline }

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double height;

  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    // Determine colors based on variant
    final Color backgroundColor = switch (variant) {
      ButtonVariant.primary => AppTheme.primary,
      ButtonVariant.secondary => AppTheme.primaryLight,
      ButtonVariant.outline => Colors.transparent,
    };

    final Color foregroundColor = switch (variant) {
      ButtonVariant.primary => Colors.white,
      ButtonVariant.secondary => AppTheme.primary,
      ButtonVariant.outline => AppTheme.primary,
    };

    final BorderSide borderSide = variant == ButtonVariant.outline
        ? const BorderSide(color: AppTheme.primary, width: 1.5)
        : BorderSide.none;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          disabledBackgroundColor: AppTheme.border,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            side: borderSide,
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: foregroundColor,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}