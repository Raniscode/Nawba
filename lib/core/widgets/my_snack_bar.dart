import 'package:flutter/material.dart';

import '../models/return_result.dart';
import '../theme/app_colors.dart';

/// Floating snackbar for a [ReturnResult]: teal on success, red on failure.
class MySnackBar {
  MySnackBar._();

  static void show(BuildContext context, ReturnResult result) {
    if (result.message.isEmpty) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: result.state ? AppColors.teal : AppColors.red,
          content: Row(
            children: [
              Icon(
                result.state ? Icons.check_circle : Icons.error_outline,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  result.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
