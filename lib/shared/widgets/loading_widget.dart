import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

// ============================================================
// LOADING WIDGET
// Reusable loading states used across the app.
// Three variants:
//   LoadingWidget()         — full screen centered spinner
//   LoadingWidget.inline()  — small inline spinner
//   LoadingWidget.overlay() — semi-transparent overlay
// ============================================================

class LoadingWidget extends StatelessWidget {
  final String? message;
  final bool overlay;
  final bool inline;

  const LoadingWidget({
    super.key,
    this.message,
    this.overlay = false,
    this.inline = false,
  });

  // Full screen loading
  const LoadingWidget.fullScreen({super.key, this.message})
      : overlay = false,
        inline = false;

  // Inline small spinner
  const LoadingWidget.inline({super.key})
      : message = null,
        overlay = false,
        inline = true;

  // Overlay loading (blocks interaction)
  const LoadingWidget.overlay({super.key, this.message})
      : overlay = true,
        inline = false;

  @override
  Widget build(BuildContext context) {
    if (inline) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
        ),
      );
    }

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ],
    );

    if (overlay) {
      return Container(
        color: Colors.black.withOpacity(0.3),
        child: Center(child: content),
      );
    }

    return Center(child: content);
  }
}

// ============================================================
// EMPTY STATE WIDGET
// Shown when a list has no data.
// Used in messages, progress, events, concerns screens.
// ============================================================

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon container
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              ),
              child: Icon(
                icon,
                size: 36,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: AppTheme.spaceLG),

            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),

            // Description
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),

            // Optional action button
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppTheme.spaceLG),
              TextButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================
// NOTIFICATION BADGE WIDGET
// Small colored badge showing notification type.
// Used on message cards to show urgent/normal/reminder.
// ============================================================

class NotificationBadge extends StatelessWidget {
  final String type; // 'urgent', 'normal', 'reminder'

  const NotificationBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final Color color = switch (type) {
      'urgent' => AppTheme.error,
      'reminder' => AppTheme.warning,
      _ => AppTheme.primary,
    };

    final Color bgColor = switch (type) {
      'urgent' => AppTheme.errorLight,
      'reminder' => AppTheme.warningLight,
      _ => AppTheme.primaryLight,
    };

    final String label = switch (type) {
      'urgent' => 'Urgent',
      'reminder' => 'Reminder',
      _ => 'Message',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// ============================================================
// APP SNACKBAR
// Consistent snackbar style for success and error messages.
// Usage:
//   AppSnackbar.show(context, 'Message sent', isError: false)
//   AppSnackbar.show(context, 'Failed to send', isError: true)
// ============================================================

class AppSnackbar {
  AppSnackbar._();

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: Colors.white,
          ),
        ),
        backgroundColor: isError ? AppTheme.error : AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        ),
        margin: const EdgeInsets.all(AppTheme.spaceMD),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}