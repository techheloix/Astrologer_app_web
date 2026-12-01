// ignore_for_file: must_be_immutable, deprecated_member_use

import 'dart:developer';
import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import 'package:astrodev_guru_customer/controllers/chatController.dart';
import 'package:astrodev_guru_customer/controllers/dailyHoroscopeController.dart';
import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/controllers/homeController.dart';
import 'package:astrodev_guru_customer/controllers/languageController.dart';
import 'package:astrodev_guru_customer/controllers/liveController.dart';
import 'package:astrodev_guru_customer/controllers/reportController.dart';
import 'package:astrodev_guru_customer/controllers/skillController.dart';
import 'package:astrodev_guru_customer/controllers/userProfileController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/views/callScreen.dart';
import 'package:astrodev_guru_customer/views/chat/ChatRejoinBanner.dart';
import 'package:astrodev_guru_customer/views/chatScreen.dart';
import 'package:astrodev_guru_customer/views/history/history_screen.dart';
import 'package:astrodev_guru_customer/views/liveAstrologerList.dart';
import 'package:astrodev_guru_customer/views/profile/editUserProfileScreen.dart';
import 'package:astrodev_guru_customer/views/searchAstrologerScreen.dart';
import 'package:astrodev_guru_customer/views/settings/notificationScreen.dart';
import 'package:astrodev_guru_customer/widget/commonCachedNetworkImage.dart';
import 'package:astrodev_guru_customer/widget/drawerWidget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../controllers/callController.dart';
import '../controllers/filtterTabController.dart';
import '../controllers/settings_controller.dart';
import '../controllers/splashController.dart';
import '../controllers/walletController.dart';
import '../utils/global.dart' as global;
import '../utils/images.dart';
import 'addMoneyToWallet.dart';
import 'call/onetooneAudio/CallRejoiningBanner.dart';
import 'call/oneToOneVideo/videocallRejoin.dart';
import 'multiDesignLayout/homescreen/homeScreenDesign4.dart';

class BottomNavigationBarScreen extends StatefulWidget {
  final int index;
  BottomNavigationBarScreen({this.index = 0}) : super();
  @override
  State<BottomNavigationBarScreen> createState() =>
      _BottomNavigationBarScreenState();
}

class _BottomNavigationBarScreenState extends State<BottomNavigationBarScreen> {
  int? currentIndex;

  List<String> iconList = [
    'assets/images/bottombar_icon/home.png',
    'assets/images/bottombar_icon/chat.png',
    'assets/images/bottombar_icon/television.png',
    'assets/images/bottombar_icon/phone-call.png',
    'assets/images/bottombar_icon/history.png',
  ];

  List<String> tabList = ['Home', 'Chat', 'Live', 'Call', 'History'];

  final filtterTabController = Get.find<FiltterTabController>();
  final homeController = Get.find<HomeController>();
  final historyController = Get.find<HistoryController>();
  final liveController = Get.find<LiveController>();
  final chatController = Get.find<ChatController>();
  final splashController = Get.find<SplashController>();
  final reportController = Get.find<ReportController>();
  final skillController = Get.find<SkillController>();
  final bottomNavigationController = Get.find<BottomNavigationController>();
  final walletController = Get.find<WalletController>();
  final languageController = Get.find<LanguageController>();
  final cController = Get.find<ChatController>();
  final settingsController = Get.find<SettingsController>();
  final dailyHoroscopeController = Get.find<DailyHoroscopeController>();
  final userProfileController = Get.find<UserProfileController>();
  late Widget homeScreen;

  @override
  void initState() {
    super.initState();
    bottomNavigationController.persistentTabController =
        PersistentTabController(initialIndex: widget.index);
    _loadData();
    homeScreen = getHomeScreen(); // Store HomeScreen only once
  }

  void _loadData() async {
    await dailyHoroscopeController.selectZodic(0);
    await dailyHoroscopeController.getHoroscopeList(
        horoscopeId: dailyHoroscopeController.signId);
  }

  List<Widget> screens() {
    return [
      homeScreen,
      ChatScreen(flag: 0),
      LiveAstrologerListScreen(isFromBottom: true),
      CallScreen(flag: 0),
      HistoryScreen(currentIndex: bottomNavigationController.historyIndex),
    ];
  }

  Widget getHomeScreen() {
    return HomeScreenDesign4(
      userDetails: bottomNavigationController.userModel,
    );
  }

  void openBottomSheetFilter(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.6,
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          color: isDark ? darkCardColor : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(15),
            topRight: Radius.circular(15),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.09,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          'Sort & Filter',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ).tr(),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topRight,
                            child: IconButton(
                              onPressed: () {
                                Get.back();
                              },
                              icon: Icon(
                                Icons.close,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(
                    thickness: 1,
                    height: 0,
                    color: isDark ? darkBorderColor : Colors.grey.shade300,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Obx(
                    () => RotatedBox(
                      quarterTurns: 1,
                      child: TabBar(
                        isScrollable: true,
                        indicatorSize: TabBarIndicatorSize.label,
                        controller: filtterTabController.filterTab,
                        indicatorColor:
                            isDark ? primarylightColor : Get.theme.primaryColor,
                        indicatorPadding: EdgeInsets.zero,
                        labelPadding: EdgeInsets.zero,
                        indicator: const BoxDecoration(),
                        indicatorWeight: 0,
                        unselectedLabelColor:
                            isDark ? Colors.white54 : Colors.grey[50],
                        onTap: (index) {
                          filtterTabController.selectedFilterIndex.value =
                              index;
                          filtterTabController.update();
                        },
                        tabs: List.generate(
                          filtterTabController.filtterList.length,
                          (ind) {
                            return RotatedBox(
                              quarterTurns: -1,
                              child: Container(
                                color: filtterTabController
                                            .selectedFilterIndex.value ==
                                        ind
                                    ? (isDark ? darkCardColor : Colors.white)
                                    : (isDark
                                        ? scaffoldDarkColor
                                        : Colors.grey[50]),
                                height: 50,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 5,
                                      decoration: BoxDecoration(
                                        borderRadius: const BorderRadius.only(
                                          topRight: Radius.circular(5),
                                          bottomRight: Radius.circular(5),
                                        ),
                                        color: filtterTabController
                                                    .selectedFilterIndex
                                                    .value ==
                                                ind
                                            ? (isDark
                                                ? primarylightColor
                                                : Get.theme.primaryColor)
                                            : Colors.transparent,
                                      ),
                                    ),
                                    Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.25,
                                      alignment: Alignment.centerLeft,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Text(
                                        filtterTabController.filtterList[ind],
                                        style: TextStyle(
                                          color: filtterTabController
                                                      .selectedFilterIndex
                                                      .value ==
                                                  ind
                                              ? (isDark
                                                  ? Colors.white
                                                  : Colors.black)
                                              : (isDark
                                                  ? Colors.white54
                                                  : Colors.black54),
                                          fontWeight: filtterTabController
                                                      .selectedFilterIndex
                                                      .value ==
                                                  ind
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ).tr(),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: TabBarView(
                        controller: filtterTabController.filterTab,
                        children: [
                          SizedBox(
                            child: RotatedBox(
                              quarterTurns: -1,
                              child: GetBuilder<ReportController>(
                                builder: (reportController) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                    child: ListView.builder(
                                      itemCount:
                                          reportController.sorting.length,
                                      padding: EdgeInsets.zero,
                                      itemBuilder: (context, index) {
                                        return RadioListTile(
                                          groupValue:
                                              reportController.groupValue,
                                          controlAffinity:
                                              ListTileControlAffinity.leading,
                                          contentPadding: EdgeInsets.zero,
                                          activeColor: isDark
                                              ? primarylightColor
                                              : Get.theme.primaryColor,
                                          value: reportController
                                              .sorting[index].id,
                                          onChanged: (val) {
                                            reportController.groupValue = val!;
                                            reportController.update();
                                          },
                                          title: Text(
                                            reportController
                                                .sorting[index].name!,
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ).tr(),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          SizedBox(
                            child: RotatedBox(
                              quarterTurns: -1,
                              child: GetBuilder<SkillController>(
                                builder: (skillController) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                    child: ListView.builder(
                                      itemCount:
                                          skillController.skillList.length,
                                      padding: EdgeInsets.zero,
                                      itemBuilder: (context, index) {
                                        return CheckboxListTile(
                                          controlAffinity:
                                              ListTileControlAffinity.leading,
                                          contentPadding: EdgeInsets.zero,
                                          activeColor: isDark
                                              ? primarylightColor
                                              : Get.theme.primaryColor,
                                          checkColor: Colors.white,
                                          value: skillController
                                              .skillList[index].isSelected,
                                          onChanged: (value) {
                                            skillController.skillList[index]
                                                .isSelected = value!;
                                            skillController.update();
                                          },
                                          title: Text(
                                            skillController
                                                .skillList[index].name,
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ).tr(),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          SizedBox(
                            child: RotatedBox(
                              quarterTurns: -1,
                              child: GetBuilder<LanguageController>(
                                builder: (languageController) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                    child: ListView.builder(
                                      itemCount: languageController
                                          .languageList.length,
                                      padding: EdgeInsets.zero,
                                      itemBuilder: (context, index) {
                                        return CheckboxListTile(
                                          controlAffinity:
                                              ListTileControlAffinity.leading,
                                          contentPadding: EdgeInsets.zero,
                                          activeColor: isDark
                                              ? primarylightColor
                                              : Get.theme.primaryColor,
                                          checkColor: Colors.white,
                                          value: languageController
                                              .languageList[index].isSelected,
                                          onChanged: (value) {
                                            languageController
                                                .languageList[index]
                                                .isSelected = value!;
                                            languageController.update();
                                          },
                                          title: Text(
                                            languageController
                                                .languageList[index]
                                                .languageName,
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ).tr(),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          SizedBox(
                            child: RotatedBox(
                              quarterTurns: -1,
                              child: GetBuilder<FiltterTabController>(
                                builder: (filtterTabController) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                    child: ListView.builder(
                                      itemCount:
                                          filtterTabController.gender.length,
                                      padding: EdgeInsets.zero,
                                      itemBuilder: (context, index) {
                                        return CheckboxListTile(
                                          controlAffinity:
                                              ListTileControlAffinity.leading,
                                          contentPadding: EdgeInsets.zero,
                                          activeColor: isDark
                                              ? primarylightColor
                                              : Get.theme.primaryColor,
                                          checkColor: Colors.white,
                                          value: filtterTabController
                                              .gender[index].isCheck,
                                          onChanged: (value) {
                                            filtterTabController
                                                .gender[index].isCheck = value!;
                                            filtterTabController.update();
                                          },
                                          title: Text(
                                            filtterTabController
                                                .gender[index].name,
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ).tr(),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Divider(
                  thickness: 1,
                  color: isDark ? darkBorderColor : Colors.grey.shade300,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 5,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 40,
                            child: OutlinedButton(
                              onPressed: () async {
                                skillController.skillFilterList = [];
                                filtterTabController.genderFilterList = [];
                                languageController.languageFilterList = [];
                                reportController.sortingFilter = null;
                                for (var i = 0;
                                    i < skillController.skillList.length;
                                    i++) {
                                  skillController.skillList[i].isSelected =
                                      false;
                                  skillController.update();
                                }
                                for (var i = 0;
                                    i < languageController.languageList.length;
                                    i++) {
                                  languageController
                                      .languageList[i].isSelected = false;
                                  languageController.update();
                                }
                                for (var i = 0;
                                    i < filtterTabController.gender.length;
                                    i++) {
                                  filtterTabController.gender[i].isCheck =
                                      false;
                                  filtterTabController.update();
                                }
                                bottomNavigationController.astrologerList = [];
                                bottomNavigationController.astrologerList
                                    .clear();
                                bottomNavigationController.isAllDataLoaded =
                                    false;
                                bottomNavigationController.skillFilterList =
                                    skillController.skillFilterList;
                                bottomNavigationController.genderFilterList =
                                    filtterTabController.genderFilterList;
                                bottomNavigationController.languageFilter =
                                    languageController.languageFilterList;
                                bottomNavigationController.applyFilter = false;
                                bottomNavigationController.update();
                                Get.back();
                                global.showOnlyLoaderDialog(context);
                                await bottomNavigationController
                                    .getAstrologerList(
                                  skills: skillController.skillFilterList,
                                  gender: filtterTabController.genderFilterList,
                                  language:
                                      languageController.languageFilterList,
                                  isLazyLoading: false,
                                );
                                global.hideLoader();
                                reportController.groupValue = 0;
                                print('done');
                                reportController.update();
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: isDark
                                      ? darkBorderColor
                                      : Colors.grey.shade400,
                                  width: 1,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                              child: Text(
                                'Reset',
                                style: TextStyle(
                                  color:
                                      isDark ? Colors.white70 : Colors.black87,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ).tr(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GetBuilder<SkillController>(
                            builder: (skillController) {
                              return SizedBox(
                                height: 40,
                                child: TextButton(
                                  onPressed: () async {
                                    skillController.skillFilterList = [];
                                    filtterTabController.genderFilterList = [];
                                    languageController.languageFilterList = [];
                                    reportController.sortingFilter = null;
                                    for (var i = 0;
                                        i < skillController.skillList.length;
                                        i++) {
                                      if (skillController
                                              .skillList[i].isSelected ==
                                          true) {
                                        skillController.skillFilterList.add(
                                          skillController.skillList[i].id!,
                                        );
                                        skillController.update();
                                      }
                                    }
                                    for (var i = 0;
                                        i < filtterTabController.gender.length;
                                        i++) {
                                      if (filtterTabController
                                              .gender[i].isCheck ==
                                          true) {
                                        filtterTabController.genderFilterList
                                            .add(
                                          filtterTabController.gender[i].name,
                                        );
                                        filtterTabController.update();
                                      }
                                    }
                                    for (var i = 0;
                                        i <
                                            languageController
                                                .languageList.length;
                                        i++) {
                                      if (languageController
                                              .languageList[i].isSelected ==
                                          true) {
                                        languageController.languageFilterList
                                            .add(
                                          languageController
                                              .languageList[i].id!,
                                        );
                                        languageController.update();
                                      }
                                    }
                                    for (var i = 0;
                                        i < reportController.sorting.length;
                                        i++) {
                                      if (reportController.groupValue ==
                                          reportController.sorting[i].id) {
                                        reportController.sortingFilter =
                                            reportController.sorting[i].value;
                                        reportController.update();
                                      }
                                    }
                                    Get.back();
                                    bottomNavigationController.astrologerList =
                                        [];
                                    bottomNavigationController.astrologerList
                                        .clear();
                                    bottomNavigationController.isAllDataLoaded =
                                        false;
                                    bottomNavigationController.applyFilter =
                                        true;
                                    bottomNavigationController.skillFilterList =
                                        skillController.skillFilterList;
                                    bottomNavigationController
                                            .genderFilterList =
                                        filtterTabController.genderFilterList;
                                    bottomNavigationController.languageFilter =
                                        languageController.languageFilterList;
                                    bottomNavigationController.sortingFilter =
                                        reportController.sortingFilter;
                                    bottomNavigationController.update();
                                    global.showOnlyLoaderDialog(context);
                                    await bottomNavigationController
                                        .getAstrologerList(
                                      skills: skillController.skillFilterList,
                                      gender:
                                          filtterTabController.genderFilterList,
                                      language:
                                          languageController.languageFilterList,
                                      sortBy: reportController.sortingFilter,
                                      isLazyLoading: true,
                                    );
                                    global.hideLoader();
                                    skillController.addFilter(
                                      catId: cController
                                          .categoryList[cController.isSelected]
                                          .id,
                                      skills: skillController.skillFilterList,
                                      language:
                                          languageController.languageFilterList,
                                      gender:
                                          filtterTabController.genderFilterList,
                                      sortBy: reportController.sortingFilter,
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    backgroundColor: isDark
                                        ? primarylightColor
                                        : Get.theme.primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: Text(
                                    'Apply',
                                    style: TextStyle(
                                      color:
                                          isDark ? Colors.black : Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ).tr(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      barrierColor: Colors.black.withOpacity(0.8),
      isScrollControlled: true,
      backgroundColor: isDark ? darkCardColor : Colors.white,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(
              height: 1,
              thickness: 0.5,
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
            ),
          ),
          title: GetBuilder<BottomNavigationController>(
            builder: (bottomNavigationController) {
              return Text(bottomNavigationController.bottomNavIndex == 0
                      ? '${global.getSystemFlagValueForLogin(global.systemFlagNameList.appName)}'
                      : bottomNavigationController.bottomNavIndex == 1
                          ? "Chat With ${global.getSystemFlagValueForLogin(global.systemFlagNameList.professionTitle)}"
                          : (bottomNavigationController.bottomNavIndex == 3
                              ? "Talk To ${global.getSystemFlagValueForLogin(global.systemFlagNameList.professionTitle)}"
                              : bottomNavigationController.bottomNavIndex == 2
                                  ? "Live ${global.getSystemFlagValueForLogin(global.systemFlagNameList.professionTitle)}"
                                  : "History"))
                  .tr();
            },
          ),
          actions: [
            GetBuilder<BottomNavigationController>(
              builder: (bottomNavCtrl) {
                return bottomNavCtrl.bottomNavIndex == 0
                    ? GetBuilder<SettingsController>(
                        builder: (settingsController) => Badge(
                          isLabelVisible:
                              settingsController.notification.isNotEmpty,
                          label: Text(
                            '${settingsController.notification.length}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          backgroundColor: Colors.green,
                          child: InkWell(
                              onTap: () {
                                settingsController.notification.clear();
                                settingsController.getNotification();
                                Get.to(() => const NotificationScreen());
                              },
                              child: Icon(Icons.notifications)),
                        ),
                      )
                    : const SizedBox();
              },
            ),
            const SizedBox(width: 15),
            GetBuilder<BottomNavigationController>(
              builder: (botbottomNavigationControllertom) {
                return botbottomNavigationControllertom.bottomNavIndex == 0
                    ? InkWell(
                        onTap: () async {
                          bool isLogin = await global.isLogin();
                          global.showOnlyLoaderDialog(context);
                          await Future.wait<void>([
                            global.splashController.getCurrentUserData(),
                            walletController.getAmount(),
                          ]);
                          walletController.update();
                          splashController.update();
                          global.hideLoader();
                          if (isLogin) {
                            Get.to(() => AddmoneyToWallet());
                          }
                        },
                        child: FaIcon(
                          FontAwesomeIcons.wallet,
                          size: 25,
                          color: primarylightColor,
                        ),
                      )
                    : SizedBox();
              },
            ),
            const SizedBox(width: 15),
            GetBuilder<BottomNavigationController>(
                builder: (botbottomNavigationControllertom) {
              return botbottomNavigationControllertom.bottomNavIndex == 0
                  ? GetBuilder<SplashController>(builder: (splashController) {
                      // log("My User profile image ${splashController.currentUser!.profile}");
                      return InkWell(
                          borderRadius: BorderRadius.circular(100.w),
                          onTap: () async {
                            bool isLogin = await global.isLogin();
                            if (isLogin) {
                              print(
                                  "prfile:- ${splashController.currentUser!.profile}");
                              global.showOnlyLoaderDialog(context);
                              await splashController.getCurrentUserData();
                              await userProfileController.getZodicImg();
                              global.hideLoader();
                              Get.to(() => EditUserProfile());
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            child: (splashController
                                            .currentUser?.profile !=
                                        null &&
                                    splashController
                                        .currentUser!.profile!.isNotEmpty)
                                ? CommonCachedNetworkImage(
                                    height: 30,
                                    width: 30,
                                    borderRadius: 100.w,
                                    imageUrl:
                                        "${splashController.currentUser!.profile}",
                                  )
                                : ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(100.w),
                                    child: Image.asset(
                                      Images.deafultUser,
                                      height: 30,
                                      width: 30,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                          ));
                    })
                  : SizedBox.shrink();
            }),
            const SizedBox(width: 1),
            GetBuilder<BottomNavigationController>(
              builder: (botbottomNavigationControllertom) {
                return botbottomNavigationControllertom.bottomNavIndex == 1 ||
                        botbottomNavigationControllertom.bottomNavIndex == 2 ||
                        botbottomNavigationControllertom.bottomNavIndex == 3
                    ? GestureDetector(
                        onTap: () {
                          Get.to(() => SearchAstrologerScreen());
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10, right: 15),
                          child: FaIcon(
                            FontAwesomeIcons.magnifyingGlass,
                            size: 20,
                          ),
                        ),
                      )
                    : SizedBox();
              },
            ),
            GetBuilder<BottomNavigationController>(
              builder: (botbottomNavigationControllertom) {
                return botbottomNavigationControllertom.bottomNavIndex == 1 ||
                        botbottomNavigationControllertom.bottomNavIndex == 3
                    ? GestureDetector(
                        onTap: () {
                          openBottomSheetFilter(context);
                          Future.wait<void>([
                            skillController.getSkills(),
                            languageController.getLanguages(),
                          ]);
                        },
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 15),
                              child: FaIcon(
                                FontAwesomeIcons.filter,
                                size: 20,
                              ),
                            ),
                            bottomNavigationController.applyFilter
                                ? Positioned(
                                    right: 4,
                                    top: 15,
                                    child: CircleAvatar(
                                      backgroundColor: Colors.blue,
                                      radius: 4,
                                    ),
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      )
                    : SizedBox();
              },
            ),
            const SizedBox(width: 10),
          ],
        ),
        drawer: DrawerWidget(),
        body: GetBuilder<BottomNavigationController>(
          builder: (bottomNavigationController) {
            return SizedBox(
              height: double.infinity,
              child: PersistentTabView(
                controller: bottomNavigationController.persistentTabController,
                onTabChanged: (index) async {
                  log('seelected index tab is ${index}');
                  await bottomNavigationController.setBottomIndex(
                    index,
                    bottomNavigationController.historyIndex,
                  );
                  if (index == 0) {
                  } else if (index == 1 || index == 3) {
                    log('list had data -> ${chatController.isSelected}');
                    if (bottomNavigationController.astrologerList.isEmpty ||
                        chatController.isSelected != 0) {
                      chatController.isSelected = 0;
                      chatController.update();
                      // Clear the list immediately so shimmer effect shows
                      bottomNavigationController.astrologerList.clear();
                      bottomNavigationController.isAllDataLoaded = false;
                      bottomNavigationController.update();

                      // Fetch data in the background without blocking UI
                      Future.microtask(() {
                        global.splashController.getCurrentUserData();
                        walletController.getAmount();
                        bottomNavigationController.getAstrologerList(
                          isLazyLoading: false,
                        );
                      });
                      walletController.update();

                      log('Selected index: ${chatController.isSelected}');
                    } else {
                      log('list has data dont reload tab ');
                    }
                  } else if (index == 2) {
                    bool isLogin = await global.isLogin();
                    log('clickeddd index: ${index}');

                    if (isLogin) {
                      Future.microtask(() {
                        bottomNavigationController.getLiveAstrologerList();
                      });
                    }
                  } else if (index == 4) {
                    bool isLogin = await global.isLogin();
                    if (isLogin) {
                      //futre wait
                      global.showOnlyLoaderDialog(context);
                      historyController.walletTransactionList = [];
                      historyController.walletTransactionList.clear();
                      historyController.walletAllDataLoaded = false;
                      Future.wait<void>([
                        global.splashController.getCurrentUserData(),
                        historyController.getPaymentLogs(
                          global.currentUserId!,
                          false,
                        ),
                        historyController.getAiChatHistory(
                          global.currentUserId!,
                          false,
                        ),
                        historyController.getWalletTransaction(
                          global.currentUserId!,
                          false,
                        ),
                      ]);
                      historyController.update();
                      global.hideLoader();
                    }
                  }
                },
                tabs: List.generate(iconList.length, (index) {
                  final isSelected =
                      bottomNavigationController.bottomNavIndex == index;
                  if (index == 0) {
                    if (bottomNavigationController.isValueShow == false) {
                      bottomNavigationController.isValueShow = true;
                    }

                    return PersistentTabConfig(
                      screen: screens().elementAt(index),
                      item: ItemConfig(
                        activeForegroundColor: primarylightColor,
                        inactiveForegroundColor:
                            isDark ? Colors.white54 : Colors.grey.shade600,
                        iconSize: 23,
                        icon: Image.asset(
                          iconList[index],
                          height: 23,
                          color: isSelected
                              ? primarylightColor
                              : (isDark
                                  ? Colors.white54
                                  : Colors.grey.shade600),
                        ),
                        title: tr(tabList[index]),
                      ),
                    );
                  } else if (index == 1) {
                    if (bottomNavigationController.isValueShowChat == false) {
                      bottomNavigationController.isValueShowChat = true;
                    }
                    return PersistentTabConfig(
                      screen: screens().elementAt(index),
                      item: ItemConfig(
                        activeForegroundColor: primarylightColor,
                        inactiveForegroundColor:
                            isDark ? Colors.white54 : Colors.grey.shade600,
                        icon: Image.asset(
                          iconList[index],
                          height: 23,
                          color: isSelected
                              ? primarylightColor
                              : (isDark
                                  ? Colors.white54
                                  : Colors.grey.shade600),
                        ),
                        title: tr(tabList[index]),
                      ),
                    );
                  } else if (index == 2) {
                    if (bottomNavigationController.isValueShowLive == false) {
                      bottomNavigationController.isValueShowLive = true;
                    }
                    return PersistentTabConfig(
                      screen: screens().elementAt(index),
                      item: ItemConfig(
                        activeForegroundColor: primarylightColor,
                        inactiveForegroundColor:
                            isDark ? Colors.white54 : Colors.grey.shade600,
                        title: tr(tabList[index]),
                        icon: Image.asset(
                          iconList[index],
                          height: 25,
                          color: isSelected
                              ? primarylightColor
                              : (isDark
                                  ? Colors.white54
                                  : Colors.grey.shade600),
                        ),
                      ),
                    );
                  } else if (index == 3) {
                    if (bottomNavigationController.isValueShowCall == false) {
                      bottomNavigationController.isValueShowCall = true;
                    }
                    return PersistentTabConfig(
                      screen: screens().elementAt(index),
                      item: ItemConfig(
                        activeForegroundColor: primarylightColor,
                        inactiveForegroundColor:
                            isDark ? Colors.white54 : Colors.grey.shade600,
                        icon: Image.asset(
                          iconList[index],
                          height: 23,
                          color: isSelected
                              ? primarylightColor
                              : (isDark
                                  ? Colors.white54
                                  : Colors.grey.shade600),
                        ),
                        title: tr(tabList[index]),
                      ),
                    );
                  } else {
                    if (bottomNavigationController.isValueShowHist == false) {
                      bottomNavigationController.isValueShowHist = true;
                    }
                    return PersistentTabConfig(
                      screen: screens().elementAt(index),
                      item: ItemConfig(
                        activeForegroundColor: primarylightColor,
                        inactiveForegroundColor:
                            isDark ? Colors.white54 : Colors.grey.shade600,
                        icon: Image.asset(
                          iconList[index],
                          height: 23,
                          color: isSelected
                              ? primarylightColor
                              : (isDark
                                  ? Colors.white54
                                  : Colors.grey.shade600),
                        ),
                        title: tr(tabList[index]),
                      ),
                    );
                  }
                }),
                navBarBuilder: (navBarConfig) => Style2BottomNavBar(
                  navBarDecoration: NavBarDecoration(
                      color: isDark ? scaffoldDarkColor : whiteColor,
                      border: Border(
                          top: BorderSide(
                              width: 0.5,
                              color: isDark
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade200))),
                  navBarConfig: navBarConfig,
                ),
              ),
            );
          },
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        floatingActionButton: Container(
          width: 80.w,
          margin: EdgeInsets.symmetric(vertical: 5.h),
          padding: EdgeInsets.symmetric(vertical: 1.h),
          child: global.isCallOrChat == 1
              ? GetBuilder<ChatController>(
                  builder: (chatcontroller) => ChatRejoinBanner())
              : global.isCallOrChat == 2
                  ? GetBuilder<CallController>(
                      builder: (chatcontroller) => const Callrejoiningbanner())
                  : global.isCallOrChat == 3
                      ? GetBuilder<CallController>(
                          builder: (chatcontroller) => const Videocallrejoin())
                      : null,
        ),
      ),
    );
  }
}
