import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class CustomBottomButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool isDark;
  CustomBottomButton({
    super.key,
    required this.title,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30.w),
          color: isDark ? primarylightColor : Get.theme.primaryColor,
        ),
        height: 45,
        alignment: Alignment.center,
        width: double.infinity,
        child: Text(
          title,
          style: Get.theme.textTheme.titleMedium!.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
              color: Colors.black),
        ).tr(),
      ),
    );
  }
}
