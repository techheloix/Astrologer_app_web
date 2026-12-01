import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';

void showCommonDialog({
  String? title,
  String? subtitle,
  String? primaryButtonText,
  TextStyle? primaryButtonTextStyle,
  Color? secondaryButtonColor,
  Color? primaryButtonColor,
  required VoidCallback? onPrimaryPressed,
  String? secondaryButtonText,
  TextStyle? secondaryButtonTextStyle,
  VoidCallback? onSecondaryPressed,
  required bool isDark,
}) {
  Get.dialog(
    Dialog(
      backgroundColor: isDark ? darkCardColor : lightCardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.transparent,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  textAlign: TextAlign.start,
                ).tr(),
              ),
            if (subtitle != null) ...[
              const SizedBox(height: 10),
              Text(
                subtitle,
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 15.5.sp,
                  color: isDark ? Colors.white70 : Colors.grey.shade700,
                  height: 1.4,
                ),
                textAlign: TextAlign.start,
              ),
            ],
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (secondaryButtonText != null)
                  TextButton(
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      side: BorderSide(
                        color: secondaryButtonColor ?? primarylightColor,
                      ),
                    ),
                    onPressed: onSecondaryPressed ?? () => Get.back(),
                    child: Text(
                      secondaryButtonText,
                      style: secondaryButtonTextStyle ??
                          TextStyle(
                            color: secondaryButtonColor ?? primarylightColor,
                          ),
                    ),
                  ),
                SizedBox(width: 3.w),
                if (primaryButtonText != null)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryButtonColor ?? primarylightColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: onPrimaryPressed ?? () => Get.back(),
                    child: Text(
                      primaryButtonText,
                      style: primaryButtonTextStyle ??
                          const TextStyle(
                            color: Colors.white,
                          ),
                    ).tr(),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
    barrierDismissible: false,
  );
}
