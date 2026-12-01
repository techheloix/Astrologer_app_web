import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class ShareButtonWidget extends StatelessWidget {
  final VoidCallback onShare;
  final String title;

  const ShareButtonWidget({
    super.key,
    required this.onShare,
    this.title = 'Share',
  });

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return OutlinedButton.icon(
      onPressed: onShare,
      icon: Image.asset(
        Images.whatsapp,
        width: 22,
        height: 22,
      ),
      label: Text(
        title,
        style: Get.textTheme.titleMedium?.copyWith(
          fontSize: 12,
          color: isDark ? primarylightColor : Colors.black,
        ),
      ).tr(),
      style: OutlinedButton.styleFrom(
        foregroundColor: isDark ? primarylightColor : Colors.black,
        side: BorderSide(
          color: isDark ? primarylightColor : Colors.black,
          width: 0.8,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.w),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 2.w,
          vertical: 5,
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
