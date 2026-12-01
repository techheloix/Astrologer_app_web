import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/profile/editUserProfileScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

void showCompleteProfileDialog(BuildContext context) {
  bool isDark = Theme.of(context).brightness == Brightness.dark;
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: isDark ? darkCardColor : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          width: MediaQuery.of(context).size.width * 0.8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                child: Image.asset(
                  Images.updateProfile,
                  height: 10.h,
                  color: isDark ? Colors.white : const Color(0xff3527F5),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Update Your Profile",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFFA7A3B),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Please update your profile to explore more services on AstroDev Guru.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.black54,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    bool isLogin = await global.isLogin();
                    if (isLogin) {
                      global.showOnlyLoaderDialog(context);
                      await global.splashController.getCurrentUserData();
                      global.hideLoader();
                      Get.to(() => EditUserProfile());
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                    backgroundColor: Get.theme.primaryColor,
                  ),
                  child: Text("Update Profile",
                      style: Get.theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    side: BorderSide(
                      color: isDark
                          ? Colors.grey.shade700
                          : const Color(0xff3527F5),
                    ),
                  ),
                  child: Text("Later",
                      style: Get.theme.textTheme.bodyMedium?.copyWith(
                          color:
                              isDark ? Colors.white70 : const Color(0xff3527F5),
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500)),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
