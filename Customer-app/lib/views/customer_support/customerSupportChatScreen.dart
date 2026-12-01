// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/views/customer_support/chatWithAstrologerAssistant.dart';
import 'package:astrodev_guru_customer/views/customer_support/chatWithCustomerSupport.dart';
import 'package:astrodev_guru_customer/widget/commonAppbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';

import '../../controllers/bottomNavigationController.dart';
import '../bottomNavigationBarScreen.dart';

class CustomerSupportChat extends StatelessWidget {
  const CustomerSupportChat({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return DefaultTabController(
      length: 2,
      child: WillPopScope(
        onWillPop: () async {
          BottomNavigationController bottomNavigationController =
              Get.find<BottomNavigationController>();
          bottomNavigationController.setIndex(0, 0);
          Get.to(() => BottomNavigationBarScreen(
                index: 0,
              ));
          return true;
        },
        child: Scaffold(
          backgroundColor: isDark ? scaffoldDarkColor : Colors.grey.shade50,
          appBar: AppBar(
            title: Text('Support Chat').tr(),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                thickness: 0.5,
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
              ),
            ),
          ),
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 40,
                margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade900 : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TabBar(
                  indicator: BoxDecoration(
                    color: isDark ? primarylightColor : Get.theme.primaryColor,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  labelColor: isDark ? Colors.black : Colors.white,
                  unselectedLabelColor:
                      isDark ? Colors.white70 : Colors.black87,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  tabs: [
                    Tab(
                      child: Text(
                        'Customer Support',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15.sp),
                      ).tr(),
                    ),
                    Tab(
                      child: Text(
                        'Astrologer Assistant',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15.sp),
                      ).tr(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(children: [
                  ChatWithCustomerSupport(),
                  ChatWithAstrologerAssistant(),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
