import 'dart:async';
import 'dart:developer';
import 'package:astrodev_guru_customer/controllers/homeController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import '../controllers/splashController.dart';

class Languagescreen extends StatefulWidget {
  Languagescreen({super.key});

  @override
  State<Languagescreen> createState() => _LanguagescreenState();
}

class _LanguagescreenState extends State<Languagescreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  void _init() async {
    await _loadSelectedLanguage();
    log('Language setup complete!');
  }

  Future<void> _loadSelectedLanguage() async {
    final completer = Completer<void>();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      Get.find<HomeController>().cIndex =
          prefs.getInt('selectedLanguageIndex') ?? 0;
      log('lang new index is -> ${Get.find<HomeController>().lan.length}');
      for (int i = 0; i < Get.find<HomeController>().lan.length; i++) {
        Get.find<HomeController>().lan[i].isSelected =
            i == Get.find<HomeController>().cIndex;
        log('lang new title is -> ${Get.find<HomeController>().lan[i].title}');
      }
      Get.find<HomeController>().update();
      completer.complete(); // Mark it done
    });

    return completer.future; // Await this to wait for the post-frame logic
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text('Choose Your Language').tr(),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 0.5,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
        ),
      ),
      body: GetBuilder<HomeController>(
        builder: (homeController) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 4.w,
                    mainAxisSpacing: 4.w,
                    childAspectRatio: 1.25,
                  ),
                  itemCount: homeController.lan.length,
                  itemBuilder: (context, index) {
                    final isSelected = homeController.lan[index].isSelected;
                    return InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () {
                        homeController.cIndex = index;
                        homeController.updateLan(
                          homeController.cIndex,
                        );
                        homeController.update();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark
                                  ? primarylightColor.withValues(alpha: 0.15)
                                  : Get.theme.primaryColor
                                      .withValues(alpha: 0.1))
                              : (isDark ? Colors.grey.shade900 : Colors.white),
                          border: Border.all(
                            color: isSelected
                                ? (isDark
                                    ? primarylightColor
                                    : Get.theme.primaryColor)
                                : (isDark
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade300),
                            width: isSelected ? 1 : 0.5,
                          ),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            if (!isDark)
                              BoxShadow(
                                color: isSelected
                                    ? Get.theme.primaryColor.withOpacity(0.15)
                                    : Colors.black.withOpacity(0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            else if (isSelected)
                              BoxShadow(
                                color: primarylightColor.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_off_rounded,
                                color: isSelected
                                    ? (isDark
                                        ? primarylightColor
                                        : Get.theme.primaryColor)
                                    : (isDark
                                        ? Colors.grey.shade700
                                        : Colors.grey.shade300),
                                size: 20,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 4.w, vertical: 2.h),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.black.withOpacity(0.3)
                                          : Colors.grey.shade50,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Image.asset(
                                      homeController.languageImages[index],
                                      height: 8.w,
                                      width: 8.w,
                                    ),
                                  ),
                                  SizedBox(height: 1.5.h),
                                  Text(
                                    homeController.lan[index].title,
                                    style: Get.textTheme.titleMedium!.copyWith(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    homeController.lan[index].subTitle,
                                    style: Get.textTheme.bodyMedium!.copyWith(
                                      fontSize: 13.sp,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.black54,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? scaffoldDarkColor : whiteColor,
          border: Border(
            top: BorderSide(
                width: 0.5,
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
          ),
        ),
        child: InkWell(
          onTap: () async {
            log('update index is ${Get.find<HomeController>().cIndex}');
            await updateLocale(
              Get.find<HomeController>().cIndex,
              Get.find<HomeController>(),
              context,
            );
          },
          child: Container(
            width: 100.w,
            height: 45,
            margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(30.w)),
              color: isDark ? primarylightColor : Get.theme.primaryColor,
            ),
            child: Center(
              child: Text(
                'Save',
                style: Get.textTheme.titleMedium!.copyWith(
                  fontSize: 18.sp,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ).tr(),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> updateLocale(
      int index, HomeController homeController, BuildContext context) async {
    if (index < 0 || index >= homeController.lan.length) return;
    final langCode = homeController.lan[index].lanCode;
    final locale = _getLocaleFromCode(langCode);
    await context.setLocale(locale);
    Get.updateLocale(locale);
    await refreshIt(homeController);
  }

  Locale _getLocaleFromCode(String code) {
    switch (code.toLowerCase()) {
      case 'en':
        return const Locale('en', 'US');
      case 'gu':
        return const Locale('gu', 'IN');
      case 'hi':
        return const Locale('hi', 'IN');
      case 'mr':
        return const Locale('mr', 'IN');
      case 'bn':
        return const Locale('bn', 'IN');
      case 'kn':
        return const Locale('kn', 'IN');
      case 'ml':
        return const Locale('ml', 'IN');
      case 'ta':
        return const Locale('ta', 'IN');
      case 'te':
        return const Locale('te', 'IN');
      default:
        return const Locale('en', 'US');
    }
  }

  Future<void> refreshIt(HomeController homeController) async {
    final splashController = Get.find<SplashController>();
    splashController.currentLanguageCode =
        homeController.lan[homeController.selectedIndex].lanCode;
    splashController.update();
    global.spLanguage = await SharedPreferences.getInstance();
    await global.spLanguage!.setString(
      'currentLanguage',
      splashController.currentLanguageCode,
    );
    await global.spLanguage!.setInt(
      'selectedLanguageIndex',
      homeController.selectedIndex,
    );

    log(
      'language code is  :- ${global.spLanguage!.getString('currentLanguage')}',
    );
    homeController.update();
    Get.back();
  }
}
