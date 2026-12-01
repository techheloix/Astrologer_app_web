import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/views/bottomNavigationBarScreen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../controllers/bottomNavigationController.dart';

class ContactAstrologerCottomButton extends StatelessWidget {
  const ContactAstrologerCottomButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? scaffoldDarkColor : whiteColor,
        border: Border(
          top: BorderSide(
              width: 0.5,
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
        ),
      ),
      padding: const EdgeInsets.only(left: 18, right: 18, bottom: 6, top: 5),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                BottomNavigationController bottomNavigationController =
                    Get.find<BottomNavigationController>();
                bottomNavigationController.setIndex(1, 0);
                Get.to(() => BottomNavigationBarScreen(index: 1));
              },
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF0501FF),
                  borderRadius: BorderRadius.circular(30.w),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FaIcon(
                      FontAwesomeIcons.solidCommentDots,
                      size: 13,
                      color: Colors.white,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: Text(
                        'Chat with Astrologers',
                        style: Get.theme.primaryTextTheme.bodySmall!.copyWith(
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.2,
                            wordSpacing: 0,
                            color: Colors.white),
                      ).tr(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            width: 10,
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                BottomNavigationController bottomNavigationController =
                    Get.find<BottomNavigationController>();
                bottomNavigationController.setIndex(3, 0);
                Get.to(() => BottomNavigationBarScreen(index: 3));
              },
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: primarylightColor,
                  borderRadius: BorderRadius.circular(30.w),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.phone,
                      size: 18,
                      color: Colors.white,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: Text(
                        'Call with Astrologers',
                        style: Get.theme.primaryTextTheme.bodySmall!.copyWith(
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.2,
                            wordSpacing: 0,
                            color: Colors.white),
                      ).tr(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
