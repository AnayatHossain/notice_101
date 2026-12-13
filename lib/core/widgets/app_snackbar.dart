import 'package:flutter/material.dart';

import '../const/app_colors.dart';
import '../theme/app_spacing.dart';

/// Centralized floating snackbar helper so transient feedback never stacks
/// and always matches the Notice 101 dark snackbar + orange action style.
class AppSnackbar {
  const AppSnackbar._();

  static void showAction(
    BuildContext context, {
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: duration,
        margin: EdgeInsets.all(context.spacing.md),
        content: Text(message),
        action: SnackBarAction(
          label: actionLabel,
          textColor: AppColors.snackbarRetryOrange,
          onPressed: onAction,
        ),
      ),
    );
  }

  static void showInfo(BuildContext context, {required String message}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        margin: EdgeInsets.all(context.spacing.md),
        content: Text(message),
      ),
    );
  }
}
