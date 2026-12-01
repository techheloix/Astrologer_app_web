// ignore_for_file: must_be_immutable, deprecated_member_use

import 'dart:developer';
import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import 'package:astrodev_guru_customer/widget/commonCachedNetworkImage.dart';
import 'package:astrodev_guru_customer/controllers/languageController.dart';
import 'package:astrodev_guru_customer/controllers/reportController.dart';
import 'package:astrodev_guru_customer/controllers/reportTabFiltter.dart';
import 'package:astrodev_guru_customer/controllers/reviewController.dart';
import 'package:astrodev_guru_customer/controllers/skillController.dart';
import 'package:astrodev_guru_customer/views/addMoneyToWallet.dart';
import 'package:astrodev_guru_customer/views/reportTypeScreen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../controllers/walletController.dart';
import '../utils/AppColors.dart';
import '../utils/images.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'astrologerProfile/astrologerProfile.dart';

class GetReportScreen extends StatefulWidget {
  GetReportScreen({Key? key}) : super(key: key);

  @override
  State<GetReportScreen> createState() => _GetReportScreenState();
}

class _GetReportScreenState extends State<GetReportScreen> {
  final reportController = Get.find<ReportController>();
  final reportFilter = Get.find<ReportFilterTabController>();
  final skillController = Get.find<SkillController>();
  final languageController = Get.find<LanguageController>();
  final bottomController = Get.find<BottomNavigationController>();
  final walletController = Get.find<WalletController>();
  @override
  void initState() {
    super.initState();
    paginateTask();
  }

  void paginateTask() {
    bottomController.getReportscrollController.addListener(() async {
      log('start pagination ${bottomController.isAllDataLoaded}');
      if (bottomController.getReportscrollController.position.pixels ==
              bottomController
                  .getReportscrollController.position.maxScrollExtent &&
          !bottomController.isAllDataLoaded) {
        bottomController.isMoreDataAvailable = true;
        bottomController.update();
        if (bottomController.selectedCatId == null ||
            bottomController.selectedCatId! == 0) {
          if (bottomController.isChatAstroDataLoadedOnce == false) {
            bottomController.isChatAstroDataLoadedOnce = true;
            bottomController.update();
            bottomController.getAstrologerList(
                skills: bottomController.skillFilterList,
                gender: bottomController.genderFilterList,
                language: bottomController.languageFilter,
                sortBy: bottomController.sortingFilter,
                isLazyLoading: true);
            bottomController.isChatAstroDataLoadedOnce = false;
            bottomController.update();
          }
        } else {
          bottomController.astrologerList = [];
          bottomController.astrologerList.clear();
          bottomController.isAllDataLoaded = false;
          bottomController.update();
          bottomController.astroCat(
              id: bottomController.selectedCatId!, isLazyLoading: true);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    Color mainTextColor = isDark ? Colors.white : Colors.black;
    Color subTextColor = isDark ? Colors.white70 : Colors.black54;
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 0.5,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
        ),
        title: Text('Get Detailed Report').tr(),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          bottomController.astrologerList = [];
          bottomController.astrologerList.clear();
          bottomController.isAllDataLoaded = false;
          bottomController.update();
          await bottomController.getAstrologerList(isLazyLoading: false);
        },
        child:
            GetBuilder<BottomNavigationController>(builder: (bottomController) {
          return bottomController.astrologerList.isEmpty
              ? Center(
                  child: Text('Astrologer not Available').tr(),
                )
              : ListView.builder(
                  itemCount: bottomController.astrologerList.length,
                  shrinkWrap: true,
                  controller: bottomController.getReportscrollController,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () async {
                        Get.find<ReviewController>().getReviewData(
                            bottomController.astrologerList[index].id!);
                        global.showOnlyLoaderDialog(context);
                        await bottomController.getAstrologerbyId(
                            bottomController.astrologerList[index].id!);
                        global.hideLoader();
                        Get.to(() => AstrologerProfile(index: index));
                      },
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4.w),
                              color: isDark ? darkCardColor : lightCardColor,
                              border: Border.all(
                                  color: isDark
                                      ? darkBorderColor
                                      : primarylightColor.withValues(
                                          alpha: 0.5),
                                  width: 0.5),
                            ),
                            margin: EdgeInsets.symmetric(
                                vertical: 0.5.h, horizontal: 3.w),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    children: [
                                      Stack(
                                        children: [
                                          Container(
                                            height: 15.h,
                                            width: 13.h,
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(2.w),
                                              child: CommonCachedNetworkImage(
                                                height: 15.h,
                                                width: 13.h,
                                                imageUrl:
                                                    '${bottomController.astrologerList[index].profileImage}',
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                              right: 0,
                                              child: Image.asset(
                                                Images.right,
                                                height: 18,
                                              ))
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Image.asset(
                                            Images.userProfile,
                                            height: 10,
                                            width: 10,
                                            color: subTextColor,
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          Text(
                                            '${bottomController.astrologerList[index].totalOrder} orders',
                                            style: Get.theme.primaryTextTheme
                                                .bodySmall!
                                                .copyWith(
                                              fontWeight: FontWeight.w400,
                                              color: subTextColor,
                                              fontSize: 12.sp,
                                            ),
                                          ).tr(),
                                        ],
                                      )
                                    ],
                                  ),
                                  SizedBox(width: 2.w),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    bottomController
                                                                .astrologerList[
                                                                    index]
                                                                .name!
                                                                .length >
                                                            16
                                                        ? '${bottomController.astrologerList[index].name!.substring(0, 16)}..'
                                                        : bottomController
                                                            .astrologerList[
                                                                index]
                                                            .name!,
                                                    style: TextStyle(
                                                        color: mainTextColor,
                                                        fontSize: 17.sp,
                                                        fontWeight:
                                                            FontWeight.w700),
                                                  ).tr(),
                                                  SizedBox(
                                                    width: 2.w,
                                                  ),
                                                  Icon(
                                                    CupertinoIcons
                                                        .checkmark_seal_fill,
                                                    color:
                                                        const Color(0xFF49AA4C),
                                                    size: 18.sp,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),
                                          bottomController.astrologerList[index]
                                                      .allSkill ==
                                                  ""
                                              ? const SizedBox()
                                              : Row(
                                                  children: [
                                                    Icon(
                                                      Icons.pix_rounded,
                                                      size: 17.sp,
                                                      color: subTextColor,
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        bottomController
                                                            .astrologerList[
                                                                index]
                                                            .allSkill
                                                            .toString()
                                                            .replaceAll(
                                                                ",", " • "),
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            color: subTextColor,
                                                            fontSize: 15.sp),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ).tr(),
                                                    ),
                                                  ],
                                                ),
                                          const SizedBox(height: 5),
                                          bottomController.astrologerList[index]
                                                      .languageKnown ==
                                                  ""
                                              ? const SizedBox()
                                              : Row(
                                                  children: [
                                                    Image.asset(
                                                      "assets/images/translation.png",
                                                      height: 2.5.h,
                                                      width: 4.w,
                                                      color: subTextColor,
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        bottomController
                                                            .astrologerList[
                                                                index]
                                                            .languageKnown
                                                            .toString()
                                                            .replaceAll(
                                                                ",", " • "),
                                                        style: Get
                                                            .theme
                                                            .primaryTextTheme
                                                            .bodySmall!
                                                            .copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                color:
                                                                    subTextColor,
                                                                fontSize:
                                                                    15.sp),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ).tr(),
                                                    ),
                                                  ],
                                                ),
                                          const SizedBox(height: 5),
                                          Row(
                                            children: [
                                              Icon(
                                                CupertinoIcons.layers_alt_fill,
                                                size: 17.sp,
                                                color: subTextColor,
                                              ),
                                              SizedBox(width: 1.w),
                                              global.buildTranslatedText(
                                                'Experience : ${bottomController.astrologerList[index].experienceInYears} Years',
                                                Get.theme.primaryTextTheme
                                                    .bodySmall!
                                                    .copyWith(
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color: subTextColor,
                                                        fontSize: 15.sp),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 2.w,
                                                  vertical: 0.4.w,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.green,
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      CupertinoIcons.star_fill,
                                                      color: Colors.white,
                                                      size: 13.sp,
                                                    ),
                                                    SizedBox(width: 1.w),
                                                    Text(
                                                      double.parse(
                                                        bottomController
                                                            .astrologerList[
                                                                index]
                                                            .rating
                                                            .toString(),
                                                      ).toStringAsFixed(1),
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 13.sp,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: global.getSystemFlagValueForLogin(
                                                            global
                                                                .systemFlagNameList
                                                                .walletType) ==
                                                        "Wallet"
                                                    ? Text(
                                                        '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${bottomController.astrologerList[index].reportRate}/report',
                                                        style: Get
                                                            .theme
                                                            .textTheme
                                                            .titleMedium!
                                                            .copyWith(
                                                          color: mainTextColor,
                                                          fontSize: 14.sp,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ).tr()
                                                    : Row(
                                                        children: [
                                                          Text(
                                                            '${bottomController.astrologerList[index].reportRate}',
                                                            style: Get
                                                                .theme
                                                                .textTheme
                                                                .titleMedium!
                                                                .copyWith(
                                                              color:
                                                                  mainTextColor,
                                                              fontSize: 14.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ).tr(),
                                                          SizedBox(
                                                            width: 0.6.w,
                                                          ),
                                                          Image.network(
                                                            global.getSystemFlagValueForLogin(
                                                                global
                                                                    .systemFlagNameList
                                                                    .coinIcon),
                                                            height: 1.6.h,
                                                            errorBuilder: (context,
                                                                    error,
                                                                    stackTrace) =>
                                                                Image.asset(
                                                              'assets/images/coin.png',
                                                              height: 1.6.h,
                                                            ),
                                                          ),
                                                          Text(
                                                            '/report',
                                                            style: Get
                                                                .theme
                                                                .textTheme
                                                                .titleMedium!
                                                                .copyWith(
                                                              color:
                                                                  mainTextColor,
                                                              fontSize: 14.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ).tr(),
                                                        ],
                                                      ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          IntrinsicHeight(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: GestureDetector(
                                                    onTap: () async {
                                                      bool isLogin =
                                                          await global
                                                              .isLogin();
                                                      if (isLogin) {
                                                        double charge = double
                                                            .parse(bottomController
                                                                .astrologerList[
                                                                    index]
                                                                .reportRate
                                                                .toString());
                                                        if (charge <=
                                                            global
                                                                .splashController
                                                                .currentUser!
                                                                .walletAmount!) {
                                                          global
                                                              .showOnlyLoaderDialog(
                                                                  context);
                                                          reportController
                                                                  .searchString =
                                                              null;
                                                          reportController
                                                              .reportTypeList = [];
                                                          reportController
                                                              .reportTypeList
                                                              .clear();
                                                          reportController
                                                                  .isAllDataLoaded =
                                                              false;
                                                          reportController
                                                              .update();
                                                          await reportController
                                                              .getReportTypes(
                                                                  null, false);
                                                          global.hideLoader();
                                                          Get.to(() =>
                                                              ReportTypeScreen(
                                                                astrologerId:
                                                                    bottomController
                                                                        .astrologerList[
                                                                            index]
                                                                        .id!,
                                                                astrologerName:
                                                                    bottomController
                                                                        .astrologerList[
                                                                            index]
                                                                        .name!,
                                                              ));
                                                        } else {
                                                          global
                                                              .showOnlyLoaderDialog(
                                                                  context);
                                                          await walletController
                                                              .getAmount();
                                                          global.hideLoader();

                                                          global.showMinimumBalancePopup(
                                                              context,
                                                              (charge * 5)
                                                                  .toString(),
                                                              '${bottomController.astrologerList[index].name!}',
                                                              walletController
                                                                  .payment,
                                                              "Report",
                                                              isForGift: true);
                                                        }
                                                      }
                                                    },
                                                    child: Container(
                                                      height: 35,
                                                      alignment:
                                                          Alignment.center,
                                                      decoration: BoxDecoration(
                                                        color: isDark
                                                            ? const Color(
                                                                0xFF2D1F18)
                                                            : const Color(
                                                                0xFFFFF1CA),
                                                        border: Border.all(
                                                            color: isDark
                                                                ? primarylightColor
                                                                : Get.theme
                                                                    .primaryColor,
                                                            width: 1),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    18.sp),
                                                      ),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Icon(
                                                            Icons.description,
                                                            color: isDark
                                                                ? primarylightColor
                                                                : Get.theme
                                                                    .primaryColor,
                                                            size: 16.sp,
                                                          ),
                                                          const SizedBox(
                                                              width: 5),
                                                          Text(
                                                            "Get Report",
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: TextStyle(
                                                                color: isDark
                                                                    ? primarylightColor
                                                                    : Get.theme
                                                                        .primaryColor,
                                                                fontSize: 14.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600),
                                                          ).tr(),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          bottomController.isMoreDataAvailable == true &&
                                  !bottomController.isAllDataLoaded &&
                                  bottomController.astrologerList.length - 1 ==
                                      index
                              ? const CircularProgressIndicator()
                              : const SizedBox(),
                          index == bottomController.astrologerList.length - 1
                              ? const SizedBox(
                                  height: 50,
                                )
                              : const SizedBox()
                        ],
                      ),
                    );
                  },
                );
        }),
      ),
      bottomNavigationBar: Container(
        height: 45,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black54, width: 1),
        ),
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                      context: context,
                      builder: (context) {
                        return SingleChildScrollView(
                          child:
                              GetBuilder<ReportController>(builder: (report) {
                            return SizedBox(
                              child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 15, right: 8, top: 8),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('Sort by').tr(),
                                          IconButton(
                                              onPressed: () {
                                                Get.back();
                                              },
                                              icon: Icon(Icons.close))
                                        ],
                                      ),
                                    ),
                                    ListView.builder(
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        shrinkWrap: true,
                                        itemCount: reportController
                                            .reportSorting.length,
                                        itemBuilder: (context, index) {
                                          return Column(
                                            children: [
                                              GestureDetector(
                                                onTap: () async {
                                                  for (var i = 0;
                                                      i <
                                                          reportController
                                                              .reportSorting
                                                              .length;
                                                      i++) {
                                                    if (reportController
                                                            .reportSorting[i]
                                                            .isSeledted ==
                                                        false) {
                                                      if (i == index) {
                                                        reportController
                                                            .reportSorting[
                                                                index]
                                                            .isSeledted = true;
                                                        reportController
                                                            .update();
                                                        print(
                                                            'aif ${reportController.reportSorting[index].name} ${reportController.reportSorting[index].isSeledted}');
                                                      } else {
                                                        reportController
                                                            .reportSorting[i]
                                                            .isSeledted = false;
                                                        print(
                                                            'else ${reportController.reportSorting[i].name} ${reportController.reportSorting[i].isSeledted}');
                                                      }
                                                    } else {
                                                      reportController
                                                          .reportSorting[i]
                                                          .isSeledted = false;
                                                      print(
                                                          'else ${reportController.reportSorting[i].name} ${reportController.reportSorting[i].isSeledted}');
                                                    }
                                                  }
                                                  print(
                                                      'if ${reportController.reportSorting[index].isSeledted} ${reportController.reportSorting[index].name}');
                                                  if (reportController
                                                          .reportSorting[index]
                                                          .isSeledted ==
                                                      true) {
                                                    global.showOnlyLoaderDialog(
                                                        context);
                                                    await reportController
                                                        .getAstrologerSorting(
                                                            reportController
                                                                .reportSorting[
                                                                    index]
                                                                .value!);
                                                    global.hideLoader();
                                                  }
                                                  Get.back();
                                                  reportController.update();
                                                },
                                                child: Container(
                                                  color: reportController
                                                              .reportSorting[
                                                                  index]
                                                              .isSeledted ==
                                                          true
                                                      ? Colors.grey.shade200
                                                      : Colors.transparent,
                                                  child: Align(
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                left: 15,
                                                                top: 8,
                                                                bottom: 8),
                                                        child: Text(
                                                                reportController
                                                                    .reportSorting[
                                                                        index]
                                                                    .name!)
                                                            .tr(),
                                                      )),
                                                ),
                                              ),
                                              Divider(height: 0)
                                            ],
                                          );
                                        })
                                  ]),
                            );
                          }),
                        );
                      });
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.sort,
                      size: 18,
                    ),
                    SizedBox(
                      width: 15,
                    ),
                    Text('SORT').tr()
                  ],
                ),
              ),
              VerticalDivider(
                thickness: 2,
              ),
              GestureDetector(
                onTap: () {
                  for (var i = 0; i < reportFilter.gender.length; i++) {
                    reportFilter.gender[i].isCheck = false;
                    reportFilter.update();
                  }
                  openBottomSheetFilter(context);
                  skillController.getSkills();
                  languageController.getLanguages();
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.sort,
                      size: 18,
                    ),
                    SizedBox(
                      width: 15,
                    ),
                    Text('Filter').tr()
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
                        controller: reportFilter.reportFilterTab,
                        indicatorColor:
                            isDark ? primarylightColor : Get.theme.primaryColor,
                        indicatorPadding: EdgeInsets.zero,
                        labelPadding: EdgeInsets.zero,
                        indicator: const BoxDecoration(),
                        indicatorWeight: 0,
                        unselectedLabelColor:
                            isDark ? Colors.white54 : Colors.grey[50],
                        onTap: (index) {
                          reportFilter.selectedFilterIndex.value = index;
                          reportFilter.update();
                        },
                        tabs: List.generate(
                          reportFilter.reportFilter.length,
                          (ind) {
                            return RotatedBox(
                              quarterTurns: -1,
                              child: Container(
                                color: reportFilter.selectedFilterIndex.value ==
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
                                        color: reportFilter.selectedFilterIndex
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
                                          horizontal: 8),
                                      child: Text(
                                        reportFilter.reportFilter[ind],
                                        style: TextStyle(
                                          color: reportFilter
                                                      .selectedFilterIndex
                                                      .value ==
                                                  ind
                                              ? (isDark
                                                  ? Colors.white
                                                  : Colors.black)
                                              : (isDark
                                                  ? Colors.white54
                                                  : Colors.black54),
                                          fontWeight: reportFilter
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
                        controller: reportFilter.reportFilterTab,
                        children: [
                          SizedBox(
                            child: RotatedBox(
                              quarterTurns: -1,
                              child: GetBuilder<SkillController>(
                                builder: (c) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 10),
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
                                          checkColor: isDark
                                              ? Colors.black
                                              : Colors.white,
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
                                builder: (c) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 10),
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
                                          checkColor: isDark
                                              ? Colors.black
                                              : Colors.white,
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
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                child: ListView.builder(
                                  itemCount: reportFilter.gender.length,
                                  padding: EdgeInsets.zero,
                                  itemBuilder: (context, index) {
                                    return GetBuilder<
                                        ReportFilterTabController>(
                                      builder: (filterController) {
                                        return CheckboxListTile(
                                          controlAffinity:
                                              ListTileControlAffinity.leading,
                                          contentPadding: EdgeInsets.zero,
                                          activeColor: isDark
                                              ? primarylightColor
                                              : Get.theme.primaryColor,
                                          checkColor: isDark
                                              ? Colors.black
                                              : Colors.white,
                                          value: reportFilter
                                              .gender[index].isCheck,
                                          onChanged: (value) {
                                            reportFilter.gender[index].isCheck =
                                                value!;
                                            reportFilter.update();
                                          },
                                          title: Text(
                                            reportFilter.gender[index].name,
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ).tr(),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox()
                        ],
                      ),
                    ),
                  )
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SizedBox(
                            width: 0,
                            child: TextButton(
                              onPressed: () async {
                                skillController.skillFilterList = [];
                                languageController.languageFilterList = [];
                                reportController.sortingFilter = null;
                                reportFilter.genderFilterList = [];
                                bottomController.astrologerList.clear();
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
                                    i < reportFilter.gender.length;
                                    i++) {
                                  reportFilter.gender[i].isCheck = false;
                                  reportFilter.update();
                                }

                                await bottomController.getAstrologerList(
                                  skills: skillController.skillFilterList,
                                  gender: reportFilter.genderFilterList,
                                  language:
                                      languageController.languageFilterList,
                                );

                                Get.back();
                              },
                              child: Text(
                                'Reset',
                                style: TextStyle(
                                  color:
                                      isDark ? Colors.white70 : Colors.black54,
                                ),
                              ).tr(),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GetBuilder<SkillController>(
                            builder: (controller) {
                              return SizedBox(
                                width: 80,
                                height: 45,
                                child: TextButton(
                                  onPressed: () async {
                                    global.showOnlyLoaderDialog(context);
                                    skillController.skillFilterList = [];
                                    languageController.languageFilterList = [];
                                    reportController.sortingFilter = null;
                                    reportFilter.genderFilterList = [];

                                    for (var i = 0;
                                        i < skillController.skillList.length;
                                        i++) {
                                      if (skillController
                                              .skillList[i].isSelected ==
                                          true) {
                                        skillController.skillFilterList.add(
                                            skillController.skillList[i].id!);
                                        skillController.update();
                                      }
                                    }
                                    for (var i = 0;
                                        i < reportFilter.gender.length;
                                        i++) {
                                      if (reportFilter.gender[i].isCheck ==
                                          true) {
                                        reportFilter.genderFilterList
                                            .add(reportFilter.gender[i].name);
                                        reportFilter.update();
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
                                            .add(languageController
                                                .languageList[i].id!);
                                        languageController.update();
                                      }
                                    }
                                    bottomController.astrologerList = [];
                                    bottomController.getAstrologerList(
                                        skills: skillController.skillFilterList,
                                        language: languageController
                                            .languageFilterList,
                                        gender: reportFilter.genderFilterList);

                                    global.hideLoader();
                                    global.hideLoader();
                                  },
                                  child: Text(
                                    'Apply',
                                    style: TextStyle(
                                      color:
                                          isDark ? Colors.black : Colors.white,
                                    ),
                                  ).tr(),
                                  style: ButtonStyle(
                                    padding: WidgetStateProperty.all(
                                        const EdgeInsets.all(8)),
                                    backgroundColor: WidgetStateProperty.all(
                                        isDark
                                            ? primarylightColor
                                            : Get.theme.primaryColor),
                                    foregroundColor: WidgetStateProperty.all(
                                        isDark ? Colors.black : Colors.white),
                                    shape: WidgetStateProperty.all(
                                      RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(30.w),
                                      ),
                                    ),
                                  ),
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
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
    );
  }
}
