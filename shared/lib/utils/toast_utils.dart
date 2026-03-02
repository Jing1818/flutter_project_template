import 'package:flutter/material.dart';
import 'package:delightful_toast/delight_toast.dart';
import 'package:delightful_toast/toast/components/toast_card.dart';
import 'package:delightful_toast/toast/utils/enums.dart';

class ToastUtils {
  // Private constructor
  ToastUtils._();

  /// Show a quick toast message (Bottom SnackBar)
  /// [duration] defaults to 1500ms for a snappy feel
  static void show(BuildContext context, String message,
      {Duration duration = const Duration(milliseconds: 1500),
      SnackBarAction? action}) {
    // Clear current queue to prevent stacking
    ScaffoldMessenger.of(context).clearSnackBars();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            color: isDark ? Colors.black : Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: isDark ? Colors.white : Colors.black87,
        behavior: SnackBarBehavior.floating, // Floating is more modern
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: duration,
        action: action,
      ),
    );
  }

  /// Show an error toast (Bottom SnackBar)
  static void showError(BuildContext context, String message) {
    show(context, message, duration: const Duration(seconds: 2));
  }

  /// Show a Top Delight Toast
  /// [duration] defaults to 1500ms for a snappy feel
  static void showTop(BuildContext context,
      {required String title,
      String? subtitle,
      Widget? leading,
      Color? color,
      Color? titleColor,
      Color? subtitleColor,
      Duration duration = const Duration(milliseconds: 1000)}) {
    DelightToastBar(
      autoDismiss: true,
      snackbarDuration: duration,
      position: DelightSnackbarPosition.top,
      builder: (context) => ToastCard(
        leading: leading,
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: titleColor ?? Colors.white,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: subtitleColor ?? Colors.white70,
                ),
              )
            : null,
        color: color ?? Theme.of(context).primaryColor,
      ),
    ).show(context);
  }

  /// Show a Success Top Toast
  static void showSuccess(BuildContext context, String message) {
    showTop(
      context,
      title: message,
      leading: const Icon(Icons.check_circle_outline, color: Colors.white),
      color: Theme.of(context).primaryColor,
    );
  }

  /// Show an Error Top Toast
  static void showTopError(BuildContext context, String message) {
    showTop(
      context,
      title: message,
      leading: const Icon(Icons.error_outline, color: Colors.white),
      color: Colors.redAccent,
    );
  }

  /// Show an Info Top Toast
  static void showInfo(BuildContext context, String message) {
    showTop(
      context,
      title: message,
      leading: const Icon(Icons.info_outline, color: Colors.white),
      color: Theme.of(context).primaryColor,
    );
  }
}
