import 'dart:async';
import 'package:flutter/material.dart';

class AppServices {
  static void showMaterialBanner({
    required BuildContext context,
    required String message,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentMaterialBanner();
    messenger.showMaterialBanner(
      MaterialBanner(
        backgroundColor:
            backgroundColor?.withValues(alpha: 0.3) ?? Colors.grey.shade300,
        elevation: 0,
        dividerColor: Colors.transparent,
        content: Text(
          message,
          style: TextStyle(
            color: backgroundColor ?? Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        leading: Icon(
          Icons.info_outline,
          color: backgroundColor ?? Colors.black54,
        ),
        actions: [
          TextButton(
            onPressed: () {
              messenger.hideCurrentMaterialBanner();
            },
            child: Text(
              'Dismiss',
              style: TextStyle(
                color: backgroundColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
    Timer(duration, () {
      messenger.hideCurrentMaterialBanner();
    });
  }
}
