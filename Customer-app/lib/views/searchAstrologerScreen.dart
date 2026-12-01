// ignore_for_file: must_be_immutable, deprecated_member_use

import 'dart:developer';
import 'package:astrodev_guru_customer/controllers/astromallController.dart';
import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import 'package:astrodev_guru_customer/controllers/callController.dart';
import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/controllers/search_controller.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/astromall/astromallScreen.dart';
import 'package:astrodev_guru_customer/views/astromall/productDetailScreen.dart';
import 'package:astrodev_guru_customer/views/bottomNavigationBarScreen.dart';
import 'package:astrodev_guru_customer/views/callIntakeFormScreen.dart';
import 'package:astrodev_guru_customer/views/liveAstrologerList.dart';
import 'package:astrodev_guru_customer/widget/popular_search_widget.dart';
import 'package:astrodev_guru_customer/widget/topServicesWidget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

import 'package:responsive_sizer/responsive_sizer.dart';
import '../controllers/chatController.dart';
import '../controllers/reviewController.dart';
import '../controllers/walletController.dart';
import '../utils/CornerBanner.dart';
import 'astrologerProfile/astrologerProfile.dart';

class SearchAstrologerScreen extends StatelessWidget {
  final String type;
  SearchAstrologerScreen({Key? key, this.type = 'Chat'}) : super(key: key);
  final chatController = ChatController();
  final walletController = Get.find<WalletController>();
  final bottomNavigationController = Get.find<BottomNavigationController>();
  final callController = Get.find<CallController>();
  final searchControllerr = Get.find<SearchControllerCustom>();
  final historyController = Get.find<HistoryController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return WillPopScope(
      onWillPop: () async {
        final searchController = Get.find<SearchControllerCustom>();
        searchController.serachTextController.clear();
        searchController.searchText = "";
        searchController.update();
        return true;
      },
      child: Scaffold(

        appBar: PreferredSize(
          preferredSize: Size.fromHeight(10.h),
          child: Container(
            alignment: Alignment.bottomCenter,
            height: 10.h,
            margin: EdgeInsets.only(top: 2.h),
            child: AppBar(
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                ),
              ),
              leading: InkWell(
                onTap: () {
                  final searchController = Get.find<SearchControllerCustom>();
                  searchController.serachTextController.clear();
                  searchController.searchText = "";
                  searchController.update();
                  Get.back();
                },
                child: Container(
                  height: 6.h,
                  width: 8.w,
                  child: Icon(
                    Icons.arrow_back,
                  ),
                ),
              ),
              title: GetBuilder<SearchControllerCustom>(
                  builder: (searchController) {
                return Container(
                  decoration: BoxDecoration(
                    color: isDark ? scaffoldDarkColor : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: isDark ? darkBorderColor : Colors.grey,
                        width: 0.1.w),
                  ),
                  width: 86.w,
                  height: 6.h,
                  child: Center(
                    child: TextField(
                      controller: searchController.serachTextController,
                      style: TextStyle(
                          color: isDark ? Colors.white : Colors.black),
                      onSubmitted: (value) async {
                        searchController.searchFnode.unfocus();
                        // global.showOnlyLoaderDialog(context);
                        searchController.astrologerList.clear();
                        searchController.astroProduct.clear();
                        searchController.isAllDataLoaded = false;
                        searchController.isAllDataLoadedForAstromall = false;
                        searchController.searchString =
                            searchController.serachTextController.text;
                        log("searchASTRO");
                        log("${searchController.searchString == ""}");
                        searchController.update();
                        await searchController.getSearchResult(
                            searchController.serachTextController.text,
                            null,
                            false);
                        searchController.update();
                      },
                      onChanged: (value) async {
                        if (value.length == 0) {
                          searchController.astrologerList.clear();
                          searchController.astroProduct.clear();
                        }
                      },
                      focusNode: searchControllerr.searchFnode,
                      decoration: InputDecoration(
                          hintText: tr("Type Here To Search"),
                          hintStyle: TextStyle(
                              fontSize: 16.sp,
                              color: isDark ? Colors.white54 : Colors.grey),
                          labelStyle: TextStyle(
                              fontSize: 16.sp,
                              color: isDark ? Colors.white54 : Colors.grey),
                          border:
                              OutlineInputBorder(borderSide: BorderSide.none),
                          suffixIcon: InkWell(
                            onTap: () async {
                              searchController.searchFnode.unfocus();
                              // global.showOnlyLoaderDialog(context);
                              searchController.astrologerList.clear();
                              searchController.astroProduct.clear();
                              searchController.isAllDataLoaded = false;
                              searchController.isAllDataLoadedForAstromall =
                                  false;
                              searchController.searchString =
                                  searchController.serachTextController.text;
                              log("searchASTRO");
                              log("${searchController.searchString == ""}");
                              searchController.update();
                              await searchController.getSearchResult(
                                  searchController.serachTextController.text,
                                  null,
                                  false);
                              searchController.update();
                            },
                            child: Icon(Icons.search,
                                color:
                                    isDark ? Colors.white70 : Colors.black54),
                          )),
                    ),
                  ),
                );
              }),
              actions: [],
            ),
          ),
        ),
        body: GetBuilder<SearchControllerCustom>(builder: (searchController) {
          return searchController.serachTextController.text == ""
              ? Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 5,
                        ),
                        Text('Top Services').tr(),
                        SizedBox(
                          height: 8,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TopServicesWidget(
                                  icon: Icons.phone,
                                  color: Color.fromARGB(255, 212, 228, 241),
                                  text: 'Call',
                                  onTap: () {
                                    BottomNavigationController
                                        bottomNavigationController =
                                        Get.find<BottomNavigationController>();
                                    bottomNavigationController.setIndex(3, 0);
                                    Get.to(() => BottomNavigationBarScreen(
                                          index: 3,
                                        ));
                                  }, isDark: isDark,
                                ),
                                TopServicesWidget(
                                  icon: Icons.chat,
                                  color: Color.fromARGB(255, 238, 221, 236),
                                  text: 'Chat',
                                  onTap: () {
                                    final bottomNavigationController =
                                        Get.find<BottomNavigationController>();
                                    bottomNavigationController.setIndex(1, 0);
                                    Get.to(() => BottomNavigationBarScreen(
                                          index: 1,
                                        ));
                                  },
                                  isDark: isDark,
                                ),
                                TopServicesWidget(
                                  icon: Icons.live_tv,
                                  color: Color.fromARGB(255, 235, 236, 221),
                                  text: 'Live',
                                  onTap: () {
                                    Get.to(() => LiveAstrologerListScreen());
                                  },
                                  isDark: isDark,
                                ),
                                TopServicesWidget(
                                    icon: Icons.shopping_bag,
                                    color: Color.fromARGB(255, 223, 240, 221),
                                    text: 'Shopping',
                                    onTap: () {
                                      Get.to(() => AstromallScreen());
                                    },isDark: isDark,)
                              ]),
                        ),
                        SizedBox(
                          height: 15,
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 50,
                      child: ListView.builder(
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          itemCount: searchController.searchData.length,
                          itemBuilder: (context, index) {
                            return GetBuilder<SearchControllerCustom>(
                                builder: (searchController) {
                              return GestureDetector(
                                onTap: () {
                                  global.showOnlyLoaderDialog(context);
                                  searchController.selectSearchTab(index);
                                  searchController.astrologerList.clear();
                                  searchController.astroProduct.clear();
                                  searchController.isAllDataLoaded = false;
                                  searchController.isAllDataLoadedForAstromall =
                                      false;
                                  searchController.searchString =
                                      searchController.searchText;
                                  searchController.update();
                                  searchController.getSearchResult(
                                      searchController.searchText, null, false);
                                  global.hideLoader();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Container(
                                      alignment: Alignment.center,
                                      margin: const EdgeInsets.only(top: 10),
                                      padding:
                                          EdgeInsets.only(left: 10, right: 10),
                                      decoration: BoxDecoration(
                                        color: searchController
                                                .searchData[index].isSelected
                                            ? (isDark
                                                ? primarylightColor
                                                    .withOpacity(0.15)
                                                : Color.fromARGB(
                                                    255, 247, 243, 213))
                                            : Colors.transparent,
                                        border: Border.all(
                                            color: searchController
                                                    .searchData[index]
                                                    .isSelected
                                                ? (isDark
                                                    ? primarylightColor
                                                    : Get.theme.primaryColor)
                                                : (isDark
                                                    ? darkBorderColor
                                                    : Colors.black)),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: Text(
                                        searchController
                                            .searchData[index].title,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black87,
                                          fontWeight: searchController
                                                  .searchData[index].isSelected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ).tr()),
                                ),
                              );
                            });
                          }),
                    ),
                    searchController.searchTabIndex == 0
                        ? Expanded(
                            child: searchController.astrologerList.isEmpty
                                ? searchResultNotFound(isDark)
                                : ListView.builder(
                                    itemCount:
                                        searchController.astrologerList.length,
                                    shrinkWrap: true,
                                    controller:
                                        searchController.searchScrollController,
                                    itemBuilder: (context, index) {
                                      final astrologer = searchController
                                          .astrologerList[index];
                                      print(
                                          "astrologer.isDiscountedPrice ${astrologer.isDiscountedPrice}");
                                      print(
                                          "astrologer.charge ${astrologer.charge}");
                                      final mainTextColor =
                                          isDark ? Colors.white : Colors.black;
                                      final subTextColor = isDark
                                          ? Colors.white70
                                          : Colors.black54;
                                      return InkWell(
                                        onTap: () async {
                                          Get.find<ReviewController>()
                                              .getReviewData(astrologer.id!);
                                          global.showOnlyLoaderDialog(context);
                                          await bottomNavigationController
                                              .getAstrologerbyId(
                                                  astrologer.id!);
                                          global.hideLoader();
                                          Get.to(() => AstrologerProfile(
                                                index: index,
                                              ));
                                        },
                                        child: Column(
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(4.w),
                                                color: isDark
                                                    ? darkCardColor
                                                    : lightCardColor,
                                                border: Border.all(
                                                    color: isDark
                                                        ? darkBorderColor
                                                        : primarylightColor
                                                            .withOpacity(0.5),
                                                    width: 0.5),
                                              ),
                                              margin: EdgeInsets.symmetric(
                                                  vertical: 0.5.h,
                                                  horizontal: 3.w),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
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
                                                                    BorderRadius
                                                                        .circular(
                                                                            2.w),
                                                                child:
                                                                    CachedNetworkImage(
                                                                  height: 15.h,
                                                                  width: 13.h,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                  imageUrl: global
                                                                      .buildImageUrl(
                                                                          '${astrologer.profileImage}'),
                                                                  placeholder: (context,
                                                                          url) =>
                                                                      const Center(
                                                                          child:
                                                                              CircularProgressIndicator()),
                                                                  errorWidget: (context,
                                                                          url,
                                                                          error) =>
                                                                      Image
                                                                          .asset(
                                                                    Images
                                                                        .deafultUser,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                    height:
                                                                        15.h,
                                                                    width: 13.h,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                            Positioned(
                                                              right: 4,
                                                              top: 4,
                                                              child:
                                                                  CircleAvatar(
                                                                radius: 11.sp,
                                                                backgroundColor: (type ==
                                                                                'Chat'
                                                                            ? astrologer
                                                                                .chatStatus
                                                                            : astrologer
                                                                                .callStatus) ==
                                                                        "Offline"
                                                                    ? Colors.red
                                                                    : (type == 'Chat' ? astrologer.chatStatus : astrologer.callStatus) ==
                                                                            "Online"
                                                                        ? Colors
                                                                            .green
                                                                        : Colors
                                                                            .grey,
                                                              ),
                                                            ),
                                                            if (astrologer
                                                                    .isBoosted ==
                                                                Images
                                                                    .ISBOOSTED)
                                                              Positioned(
                                                                left: 0,
                                                                top: 0,
                                                                child:
                                                                    CornerBanner(
                                                                  bannerPosition:
                                                                      CornerBannerPosition
                                                                          .topLeft,
                                                                  bannerColor: Colors
                                                                      .red
                                                                      .withOpacity(
                                                                          0.6),
                                                                  child: Text(
                                                                    "Boosted",
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize:
                                                                          13.sp,
                                                                      color: Colors
                                                                          .white,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                                  ).tr(),
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                        const SizedBox(
                                                            height: 10),
                                                        Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            Icon(
                                                                CupertinoIcons
                                                                    .star,
                                                                color:
                                                                    subTextColor,
                                                                size: 15.sp),
                                                            const SizedBox(
                                                                width: 5),
                                                            Text(
                                                              global.formatReviews(
                                                                  " ${astrologer.reviews.toString().split(".").first}"),
                                                              style: TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color:
                                                                      subTextColor,
                                                                  fontSize:
                                                                      14.sp),
                                                            ),
                                                          ],
                                                        )
                                                      ],
                                                    ),
                                                    SizedBox(width: 1.w),
                                                    Expanded(
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 10),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Row(
                                                                  children: [
                                                                    Text(
                                                                      astrologer.name!.length >
                                                                              16
                                                                          ? '${astrologer.name!.substring(0, 16)}..'
                                                                          : astrologer
                                                                              .name!,
                                                                      style: TextStyle(
                                                                          color:
                                                                              mainTextColor,
                                                                          fontSize: 17
                                                                              .sp,
                                                                          fontWeight:
                                                                              FontWeight.w700),
                                                                    ).tr(),
                                                                    SizedBox(
                                                                        width: 2
                                                                            .w),
                                                                    Icon(
                                                                      CupertinoIcons
                                                                          .checkmark_seal_fill,
                                                                      color: const Color(
                                                                          0xFF49AA4C),
                                                                      size:
                                                                          18.sp,
                                                                    ),
                                                                  ],
                                                                ),
                                                                if (astrologer
                                                                            .courseBadges !=
                                                                        null &&
                                                                    astrologer
                                                                        .courseBadges!
                                                                        .isNotEmpty)
                                                                  Image.asset(
                                                                    "assets/images/rewards.png",
                                                                    fit: BoxFit
                                                                        .contain,
                                                                    height:
                                                                        2.5.h,
                                                                    width: 8.w,
                                                                  ),
                                                              ],
                                                            ),
                                                            if (astrologer
                                                                        .allSkill !=
                                                                    null &&
                                                                astrologer
                                                                        .allSkill !=
                                                                    "")
                                                              Row(
                                                                children: [
                                                                  Icon(
                                                                      Icons
                                                                          .pix_rounded,
                                                                      size:
                                                                          17.sp,
                                                                      color:
                                                                          subTextColor),
                                                                  SizedBox(
                                                                      width:
                                                                          1.w),
                                                                  Container(
                                                                    width: 47.w,
                                                                    child: Text(
                                                                      astrologer
                                                                          .allSkill
                                                                          .toString()
                                                                          .replaceAll(
                                                                              ",",
                                                                              " • "),
                                                                      style: TextStyle(
                                                                          fontWeight: FontWeight
                                                                              .w400,
                                                                          color:
                                                                              subTextColor,
                                                                          fontSize:
                                                                              15.sp),
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ).tr(),
                                                                  ),
                                                                ],
                                                              ),
                                                            SizedBox(
                                                                height: 0.5.h),
                                                            if (astrologer
                                                                        .languageKnown !=
                                                                    null &&
                                                                astrologer
                                                                        .languageKnown !=
                                                                    "")
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    "assets/images/translation.png",
                                                                    height:
                                                                        2.5.h,
                                                                    width: 4.w,
                                                                    color:
                                                                        subTextColor,
                                                                  ),
                                                                  SizedBox(
                                                                      width:
                                                                          1.w),
                                                                  Container(
                                                                    width: 47.w,
                                                                    child: Text(
                                                                      astrologer
                                                                          .languageKnown
                                                                          .toString()
                                                                          .replaceAll(
                                                                              ",",
                                                                              " • "),
                                                                      style: Get
                                                                          .theme
                                                                          .primaryTextTheme
                                                                          .bodySmall!
                                                                          .copyWith(
                                                                              fontWeight: FontWeight.w400,
                                                                              color: subTextColor,
                                                                              fontSize: 15.sp),
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ).tr(),
                                                                  ),
                                                                ],
                                                              ),
                                                            SizedBox(
                                                                height: 0.5.h),
                                                            Row(
                                                              children: [
                                                                Icon(
                                                                    CupertinoIcons
                                                                        .layers_alt_fill,
                                                                    size: 17.sp,
                                                                    color:
                                                                        subTextColor),
                                                                SizedBox(
                                                                    width: 1.w),
                                                                global
                                                                    .buildTranslatedText(
                                                                  'Experience: ${astrologer.experienceInYears} Years',
                                                                  Get
                                                                      .theme
                                                                      .primaryTextTheme
                                                                      .bodySmall!
                                                                      .copyWith(
                                                                          fontWeight: FontWeight
                                                                              .w400,
                                                                          color:
                                                                              subTextColor,
                                                                          fontSize:
                                                                              15.sp),
                                                                ),
                                                              ],
                                                            ),
                                                            const SizedBox(
                                                                height: 8),
                                                            Row(
                                                              children: [
                                                                Container(
                                                                  padding: EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          2.w,
                                                                      vertical:
                                                                          0.4.w),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: Colors
                                                                        .green,
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            20),
                                                                  ),
                                                                  child: Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    children: [
                                                                      Icon(
                                                                          CupertinoIcons
                                                                              .star_fill,
                                                                          color: Colors
                                                                              .white,
                                                                          size:
                                                                              13.sp),
                                                                      SizedBox(
                                                                          width:
                                                                              1.w),
                                                                      Text(
                                                                        double.parse(astrologer.rating.toString())
                                                                            .toStringAsFixed(1),
                                                                        style:
                                                                            TextStyle(
                                                                          color:
                                                                              Colors.white,
                                                                          fontWeight:
                                                                              FontWeight.w600,
                                                                          fontSize:
                                                                              13.sp,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    width: 10),
                                                                RichText(
                                                                  text:
                                                                      TextSpan(
                                                                    children: [
                                                                      WidgetSpan(
                                                                        child:
                                                                            Icon(
                                                                          CupertinoIcons
                                                                              .cube_box_fill,
                                                                          color: isDark
                                                                              ? Colors.white70
                                                                              : Colors.blueGrey,
                                                                          size:
                                                                              14,
                                                                        ),
                                                                      ),
                                                                      TextSpan(
                                                                        text:
                                                                            " ${astrologer.totalOrder} ${tr('Orders')}",
                                                                        style: Get
                                                                            .theme
                                                                            .primaryTextTheme
                                                                            .bodySmall!
                                                                            .copyWith(
                                                                                fontWeight: FontWeight.w400,
                                                                                color: subTextColor,
                                                                                fontSize: 15.sp),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 1.h),
                                                            type == 'Chat'
                                                                ? InkWell(
                                                                    onTap:
                                                                        () async {
                                                                      bool
                                                                          isLogin =
                                                                          await global
                                                                              .isLogin();
                                                                      if (isLogin) {
                                                                        if (astrologer.chat_sections.toString() ==
                                                                            "0") {
                                                                          Get.snackbar(
                                                                              "Note",
                                                                              "${global.getSystemFlagValueForLogin(global.systemFlagNameList.professionTitle)} disabled Chat",
                                                                              backgroundColor: Colors.orange,
                                                                              colorText: Colors.white);
                                                                        } else {
                                                                          double charge = (astrologer.isDiscountedPrice == 1 && astrologer.chat_discounted_rate != null && double.tryParse(astrologer.chat_discounted_rate.toString()) != null && double.parse(astrologer.chat_discounted_rate.toString()) > 0)
                                                                              ? double.parse(astrologer.chat_discounted_rate.toString())
                                                                              : (astrologer.charge != null ? double.parse(astrologer.charge.toString()) : 0);
                                                                          await global.splashController.getCurrentUserData();
                                                                          if (charge * 5 <= global.splashController.currentUser!.walletAmount! ||
                                                                              astrologer.isFreeAvailable == true) {
                                                                            await bottomNavigationController.checkAlreadyInReq(astrologer.id!);
                                                                            if (bottomNavigationController.isUserAlreadyInChatReq ==
                                                                                false) {
                                                                              if (astrologer.chatStatus == "Online") {
                                                                                global.showOnlyLoaderDialog(context);
                                                                                await Get.to(() => CallIntakeFormScreen(
                                                                                      type: type,
                                                                                      astrologerId: astrologer.id!,
                                                                                      astrologerName: astrologer.name!,
                                                                                      astrologerProfile: astrologer.profileImage!,
                                                                                      isFreeAvailable: astrologer.isFreeAvailable!,
                                                                                      rate: charge.toString(),
                                                                                    ));
                                                                                global.hideLoader();
                                                                              } else if (astrologer.chatStatus == "Offline" || astrologer.chatStatus == "Wait Time" || astrologer.chatStatus == "Busy") {
                                                                                bottomNavigationController.dialogForJoinInWaitList(context, astrologer.name ?? "Astro", true, bottomNavigationController.astrologerbyId[0].chatStatus.toString(), astrologer.profileImage ?? "");
                                                                              }
                                                                            } else {
                                                                              bottomNavigationController.dialogForNotCreatingSession(context);
                                                                            }
                                                                          } else {
                                                                            global.showOnlyLoaderDialog(context);
                                                                            await walletController.getAmount();
                                                                            global.hideLoader();
                                                                            global.showMinimumBalancePopup(
                                                                                context,
                                                                                (charge * 5).toString(),
                                                                                '${astrologer.name!}',
                                                                                walletController.payment,
                                                                                'Chat');
                                                                          }
                                                                        }
                                                                      }
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      padding: EdgeInsets.symmetric(
                                                                          horizontal:
                                                                              6,
                                                                          vertical:
                                                                              1.h),
                                                                      decoration: BoxDecoration(
                                                                          color: astrologer.chat_sections.toString() == "0"
                                                                              ? Colors.grey.withOpacity(0.5)
                                                                              : astrologer.chatStatus == "Busy"
                                                                                  ? Colors.orangeAccent
                                                                                  : astrologer.chatStatus == "Offline"
                                                                                      ? Colors.red.shade100
                                                                                      : const Color(0xFFFFF1CA),
                                                                          border: Border.all(
                                                                              color: astrologer.chat_sections.toString() == "0"
                                                                                  ? Colors.grey.withOpacity(0.5)
                                                                                  : astrologer.chatStatus == "Busy"
                                                                                      ? Colors.orangeAccent.shade700
                                                                                      : astrologer.chatStatus == "Offline"
                                                                                          ? Colors.red
                                                                                          : Get.theme.primaryColor,
                                                                              width: 1),
                                                                          borderRadius: BorderRadius.circular(18.sp)),
                                                                      child:
                                                                          Row(
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.center,
                                                                        children: [
                                                                          Icon(
                                                                            Icons.message_rounded,
                                                                            size:
                                                                                16.sp,
                                                                            color: astrologer.chat_sections.toString() == "0"
                                                                                ? Colors.grey
                                                                                : astrologer.chatStatus == "Online"
                                                                                    ? Colors.green.shade700
                                                                                    : astrologer.chatStatus == "Busy"
                                                                                        ? Colors.orangeAccent
                                                                                        : Colors.redAccent,
                                                                          ),
                                                                          const SizedBox(
                                                                              width: 5),
                                                                          Center(
                                                                            child:
                                                                                Text(
                                                                              astrologer.chat_sections.toString() == "0"
                                                                                  ? "Disabled"
                                                                                  : astrologer.chatStatus == "Online"
                                                                                      ? "Online"
                                                                                      : astrologer.chatStatus == "Busy"
                                                                                          ? "Busy"
                                                                                          : "Offline",
                                                                              overflow: TextOverflow.ellipsis,
                                                                              style: TextStyle(
                                                                                  color: astrologer.chat_sections.toString() == "0"
                                                                                      ? Colors.grey.shade600
                                                                                      : astrologer.chatStatus == "Online"
                                                                                          ? Colors.green.shade700
                                                                                          : astrologer.chatStatus == "Busy"
                                                                                              ? Colors.orangeAccent
                                                                                              : Colors.redAccent,
                                                                                  fontSize: 14.sp,
                                                                                  fontWeight: FontWeight.w600),
                                                                            ),
                                                                          ),
                                                                          Container(
                                                                              margin: const EdgeInsets.symmetric(horizontal: 4),
                                                                              height: 15,
                                                                              width: 1,
                                                                              color: isDark ? Colors.white54 : Colors.black54),
                                                                          Text(
                                                                            'Connect at',
                                                                            style:
                                                                                Get.theme.textTheme.titleMedium!.copyWith(
                                                                              fontSize: 14.sp,
                                                                              fontWeight: FontWeight.w500,
                                                                              letterSpacing: 0,
                                                                              decoration: astrologer.isFreeAvailable == true ? TextDecoration.lineThrough : null,
                                                                              color: isDark ? Colors.black : Colors.black54,
                                                                            ),
                                                                          ).tr(),
                                                                          const SizedBox(
                                                                              width: 5),
                                                                          global
                                                                              .buildTranslatedText(
                                                                            '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${(astrologer.isDiscountedPrice == null || astrologer.isDiscountedPrice == 0 || astrologer.chat_discounted_rate == null || astrologer.chat_discounted_rate == 0) ? astrologer.charge : astrologer.chat_discounted_rate}/min',
                                                                            Get.theme.primaryTextTheme.bodySmall!.copyWith(
                                                                                fontWeight: FontWeight.w600,
                                                                                color: Colors.green[700],
                                                                                fontSize: 14.sp,
                                                                                decoration: astrologer.isFreeAvailable == true ? TextDecoration.lineThrough : null),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  )
                                                                : Row(
                                                                    children: [
                                                                      Expanded(
                                                                        child:
                                                                            InkWell(
                                                                          onTap:
                                                                              () async {
                                                                            bool
                                                                                isLogin =
                                                                                await global.isLogin();
                                                                            if (isLogin) {
                                                                              if (astrologer.call_sections.toString() == "0") {
                                                                                Get.snackbar("Note", "${global.getSystemFlagValueForLogin(global.systemFlagNameList.professionTitle)} disabled Audio Call", backgroundColor: Colors.orange, colorText: Colors.white);
                                                                              } else {
                                                                                double charge = (astrologer.isDiscountedPrice == 1 && astrologer.audio_discounted_rate != null && double.tryParse(astrologer.audio_discounted_rate.toString()) != null && double.parse(astrologer.audio_discounted_rate.toString()) > 0) ? double.parse(astrologer.audio_discounted_rate.toString()) : (astrologer.charge != null ? double.parse(astrologer.charge.toString()) : 0);
                                                                                await global.splashController.getCurrentUserData();
                                                                                if (charge * 5 <= global.splashController.currentUser!.walletAmount! || astrologer.isFreeAvailable == true) {
                                                                                  await bottomNavigationController.checkAlreadyInReqForCall(astrologer.id!);
                                                                                  if (bottomNavigationController.isUserAlreadyInCallReq == false) {
                                                                                    if (astrologer.callStatus == "Online") {
                                                                                      global.showOnlyLoaderDialog(context);
                                                                                      await Get.to(() => CallIntakeFormScreen(
                                                                                            astrologerProfile: astrologer.profileImage ?? '',
                                                                                            type: "Call",
                                                                                            astrologerId: astrologer.id!,
                                                                                            astrologerName: astrologer.name ?? '',
                                                                                            isFreeAvailable: astrologer.isFreeAvailable!,
                                                                                            rate: charge.toString(),
                                                                                          ));
                                                                                      global.hideLoader();
                                                                                    } else if (astrologer.callStatus == "Offline" || astrologer.callStatus == "Wait Time" || astrologer.callStatus == "Busy") {
                                                                                      bottomNavigationController.dialogForJoinInWaitList(context, astrologer.name ?? "Astro", true, bottomNavigationController.astrologerbyId[0].callStatus.toString(), astrologer.profileImage ?? "");
                                                                                    }
                                                                                  } else {
                                                                                    bottomNavigationController.dialogForNotCreatingSession(context);
                                                                                  }
                                                                                } else {
                                                                                  global.showOnlyLoaderDialog(context);
                                                                                  await walletController.getAmount();
                                                                                  global.hideLoader();
                                                                                  global.showMinimumBalancePopup(context, (charge * 5).toString(), '${astrologer.name!}', walletController.payment, "Call");
                                                                                }
                                                                              }
                                                                            }
                                                                          },
                                                                          child:
                                                                              Container(
                                                                            padding:
                                                                                EdgeInsets.symmetric(horizontal: 4, vertical: 0.8.h),
                                                                            decoration: BoxDecoration(
                                                                                color: astrologer.call_sections.toString() == "0"
                                                                                    ? Colors.grey.withOpacity(0.5)
                                                                                    : astrologer.callStatus == "Busy"
                                                                                        ? Colors.orangeAccent
                                                                                        : astrologer.callStatus == "Offline"
                                                                                            ? Colors.red.shade100
                                                                                            : const Color(0xFFFFF1CA),
                                                                                border: Border.all(
                                                                                    color: astrologer.call_sections.toString() == "0"
                                                                                        ? Colors.grey.withOpacity(0.5)
                                                                                        : astrologer.callStatus == "Busy"
                                                                                            ? Colors.orangeAccent.shade700
                                                                                            : astrologer.callStatus == "Offline"
                                                                                                ? Colors.red
                                                                                                : Get.theme.primaryColor,
                                                                                    width: 1),
                                                                                borderRadius: BorderRadius.circular(12.sp)),
                                                                            child:
                                                                                Row(
                                                                              mainAxisAlignment: MainAxisAlignment.center,
                                                                              children: [
                                                                                Icon(
                                                                                  Icons.call,
                                                                                  size: 15.sp,
                                                                                  color: astrologer.call_sections.toString() == "0"
                                                                                      ? Colors.grey
                                                                                      : astrologer.callStatus == "Online"
                                                                                          ? Colors.green.shade700
                                                                                          : astrologer.callStatus == "Busy"
                                                                                              ? Colors.orangeAccent
                                                                                              : Colors.redAccent,
                                                                                ),
                                                                                const SizedBox(width: 4),
                                                                                Text(
                                                                                  '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${(astrologer.isDiscountedPrice == null || astrologer.isDiscountedPrice == 0 || astrologer.chat_discounted_rate == null || astrologer.chat_discounted_rate == 0) ? astrologer.charge : astrologer.chat_discounted_rate}/m',
                                                                                  style: TextStyle(
                                                                                    fontSize: 11.sp,
                                                                                    fontWeight: FontWeight.w600,
                                                                                    color: Colors.green[700],
                                                                                    decoration: astrologer.isFreeAvailable == true ? TextDecoration.lineThrough : null,
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                          width:
                                                                              8),
                                                                      Expanded(
                                                                        child:
                                                                            InkWell(
                                                                          onTap:
                                                                              () async {
                                                                            bool
                                                                                isLogin =
                                                                                await global.isLogin();
                                                                            if (isLogin) {
                                                                              if (astrologer.call_sections.toString() == "0") {
                                                                                Get.snackbar("Note", "${global.getSystemFlagValueForLogin(global.systemFlagNameList.professionTitle)} disabled Video Call", backgroundColor: Colors.orange, colorText: Colors.white);
                                                                              } else {
                                                                                double charge = (astrologer.isDiscountedPrice == 1 && astrologer.video_discounted_rate != null && double.tryParse(astrologer.video_discounted_rate.toString()) != null && double.parse(astrologer.video_discounted_rate.toString()) > 0) ? double.parse(astrologer.video_discounted_rate.toString()) : (astrologer.videoCallRate != null ? double.parse(astrologer.videoCallRate.toString()) : 0);
                                                                                await global.splashController.getCurrentUserData();
                                                                                if (charge * 5 <= global.splashController.currentUser!.walletAmount! || astrologer.isFreeAvailable == true) {
                                                                                  await bottomNavigationController.checkAlreadyInReqForCall(astrologer.id!);
                                                                                  if (bottomNavigationController.isUserAlreadyInCallReq == false) {
                                                                                    if (astrologer.callStatus == "Online") {
                                                                                      global.showOnlyLoaderDialog(context);
                                                                                      await Get.to(() => CallIntakeFormScreen(
                                                                                            astrologerProfile: astrologer.profileImage ?? '',
                                                                                            type: "Videocall",
                                                                                            astrologerId: astrologer.id!,
                                                                                            astrologerName: astrologer.name ?? '',
                                                                                            isFreeAvailable: astrologer.isFreeAvailable!,
                                                                                            rate: charge.toString(),
                                                                                          ));
                                                                                      global.hideLoader();
                                                                                    } else if (astrologer.callStatus == "Offline" || astrologer.callStatus == "Busy" || astrologer.callStatus == "Wait Time") {
                                                                                      bottomNavigationController.dialogForJoinInWaitList(context, astrologer.name ?? "Astro", true, bottomNavigationController.astrologerbyId[0].callStatus.toString(), astrologer.profileImage ?? "");
                                                                                    }
                                                                                  } else {
                                                                                    bottomNavigationController.dialogForNotCreatingSession(context);
                                                                                  }
                                                                                } else {
                                                                                  global.showOnlyLoaderDialog(context);
                                                                                  await walletController.getAmount();
                                                                                  global.hideLoader();
                                                                                  global.showMinimumBalancePopup(context, (charge * 5).toString(), '${astrologer.name!}', walletController.payment, "Call");
                                                                                }
                                                                              }
                                                                            }
                                                                          },
                                                                          child:
                                                                              Container(
                                                                            padding:
                                                                                EdgeInsets.symmetric(horizontal: 4, vertical: 0.8.h),
                                                                            decoration: BoxDecoration(
                                                                                color: astrologer.call_sections.toString() == "0"
                                                                                    ? Colors.grey.withOpacity(0.5)
                                                                                    : astrologer.callStatus == "Busy"
                                                                                        ? Colors.orangeAccent
                                                                                        : astrologer.callStatus == "Offline"
                                                                                            ? Colors.red.shade100
                                                                                            : const Color(0xFFFFF1CA),
                                                                                border: Border.all(
                                                                                    color: astrologer.call_sections.toString() == "0"
                                                                                        ? Colors.grey.withOpacity(0.5)
                                                                                        : astrologer.callStatus == "Busy"
                                                                                            ? Colors.orangeAccent.shade700
                                                                                            : astrologer.callStatus == "Offline"
                                                                                                ? Colors.red
                                                                                                : Get.theme.primaryColor,
                                                                                    width: 1),
                                                                                borderRadius: BorderRadius.circular(12.sp)),
                                                                            child:
                                                                                Row(
                                                                              mainAxisAlignment: MainAxisAlignment.center,
                                                                              children: [
                                                                                Icon(
                                                                                  Icons.video_call,
                                                                                  size: 16.sp,
                                                                                  color: astrologer.call_sections.toString() == "0"
                                                                                      ? Colors.grey
                                                                                      : astrologer.callStatus == "Online"
                                                                                          ? Colors.green.shade700
                                                                                          : astrologer.callStatus == "Busy"
                                                                                              ? Colors.orangeAccent
                                                                                              : Colors.redAccent,
                                                                                ),
                                                                                const SizedBox(width: 4),
                                                                                Text(
                                                                                  '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${astrologer.videoCallRate ?? astrologer.charge}/m',
                                                                                  style: TextStyle(
                                                                                    fontSize: 11.sp,
                                                                                    fontWeight: FontWeight.w600,
                                                                                    color: Colors.green[700],
                                                                                    decoration: astrologer.isFreeAvailable == true ? TextDecoration.lineThrough : null,
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  )
                                                          ],
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                            searchController
                                                            .isMoreDataAvailable ==
                                                        true &&
                                                    !searchController
                                                        .isAllDataLoaded &&
                                                    searchController
                                                                .astrologerList
                                                                .length -
                                                            1 ==
                                                        index
                                                ? const CircularProgressIndicator()
                                                : const SizedBox(),
                                            if (index == 2 - 1)
                                              const SizedBox(
                                                height: 30,
                                              )
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          )
                        : Expanded(
                            child: searchController.astroProduct.isEmpty
                                ? searchResultNotFound(isDark)
                                : ListView.builder(
                                    itemCount:
                                        searchController.astroProduct.length,
                                    shrinkWrap: true,
                                    controller: searchController
                                        .searchAstromallScrollController,
                                    padding: const EdgeInsets.all(10),
                                    itemBuilder: (context, index) {
                                      return InkWell(
                                        onTap: () async {
                                          AstromallController
                                              astromallController =
                                              Get.find<AstromallController>();
                                          global.showOnlyLoaderDialog(context);
                                          print(
                                              'selected product id:- ${searchController.astroProduct[index].id}');
                                          await astromallController
                                              .getproductById(searchController
                                                  .astroProduct[index].id);
                                          global.hideLoader();
                                          Get.to(() => ProductDetailScreen(
                                              index: index));
                                        },
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Card(
                                              color: isDark
                                                  ? darkCardColor
                                                  : Colors.white,
                                              elevation: 2,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                side: BorderSide(
                                                  color: isDark
                                                      ? darkBorderColor
                                                      : Colors.grey.shade200,
                                                  width: 1,
                                                ),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Row(
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 38,
                                                      backgroundColor: isDark
                                                          ? primarylightColor
                                                          : Get.theme
                                                              .primaryColor,
                                                      child: CircleAvatar(
                                                        radius: 35,
                                                        backgroundColor: isDark
                                                            ? scaffoldDarkColor
                                                            : Colors.white,
                                                        child:
                                                            CachedNetworkImage(
                                                          imageUrl: global
                                                              .buildImageUrl(
                                                                  '${searchController.astroProduct[index].productImage}'),
                                                          imageBuilder: (context,
                                                                  imageProvider) =>
                                                              CircleAvatar(
                                                                  radius: 35,
                                                                  backgroundImage:
                                                                      imageProvider),
                                                          placeholder: (context,
                                                                  url) =>
                                                              const Center(
                                                                  child:
                                                                      CircularProgressIndicator()),
                                                          errorWidget: (context,
                                                                  url, error) =>
                                                              Image.asset(
                                                            Images.deafultUser,
                                                            fit: BoxFit.cover,
                                                            height: 50,
                                                            width: 40,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      width: 10,
                                                    ),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            searchController
                                                                .astroProduct[
                                                                    index]
                                                                .name,
                                                            style: TextStyle(
                                                              color: isDark
                                                                  ? Colors.white
                                                                  : Colors
                                                                      .black,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize: 14.sp,
                                                            ),
                                                          ).tr(),
                                                          Text(
                                                            '${searchController.astroProduct[index].features}',
                                                            style: Get.textTheme
                                                                .bodySmall!
                                                                .copyWith(
                                                              color: isDark
                                                                  ? Colors
                                                                      .white70
                                                                  : Colors
                                                                      .black87,
                                                            ),
                                                          ).tr(),
                                                          const SizedBox(
                                                              height: 8),
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Text(
                                                                'Starting from: ${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)}${searchController.astroProduct[index].amount}/-',
                                                                style: Get
                                                                    .textTheme
                                                                    .bodySmall!
                                                                    .copyWith(
                                                                  color: isDark
                                                                      ? primarylightColor
                                                                      : Colors
                                                                          .black87,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                              ).tr(),
                                                              Container(
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        10,
                                                                    vertical:
                                                                        6),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  border: Border.all(
                                                                      color: isDark
                                                                          ? primarylightColor
                                                                          : Get
                                                                              .theme
                                                                              .primaryColor,
                                                                      width: 1),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              12),
                                                                ),
                                                                child: Text(
                                                                  'Buy Now',
                                                                  style:
                                                                      TextStyle(
                                                                    color: isDark
                                                                        ? primarylightColor
                                                                        : Get
                                                                            .theme
                                                                            .primaryColor,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    fontSize:
                                                                        12.sp,
                                                                  ),
                                                                ).tr(),
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                            searchController.isMoreDataAvailableForAstromall ==
                                                        true &&
                                                    !searchController
                                                        .isAllDataLoadedForAstromall &&
                                                    searchController
                                                                .astroProduct
                                                                .length -
                                                            1 ==
                                                        index
                                                ? const CircularProgressIndicator()
                                                : const SizedBox(),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                  ],
                );
        }),
      ),
    );
  }

  Widget searchResultNotFound(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.red,
            child: Icon(
              Icons.close,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Text('oops! No result found',).tr(),
          Text('try searching something else').tr(),
          Text(
            'Popular Searches',
            style: Get.textTheme.bodySmall!.copyWith(color: Colors.grey),
          ).tr(),
          FittedBox(
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PopularSearchWidget(
                    icon: Icons.phone,
                    color: Color.fromARGB(255, 212, 228, 241),
                    text: 'Call',
                    onTap: () {
                      BottomNavigationController bottomNavigationController =
                          Get.find<BottomNavigationController>();
                      bottomNavigationController.setIndex(3, 0);
                      Get.to(() => BottomNavigationBarScreen(
                            index: 3,
                          ));
                    }, isDark: isDark,
                  ),
                  PopularSearchWidget(
                    icon: Icons.chat,
                    color: Color.fromARGB(255, 238, 221, 236),
                    text: 'Chat',
                    onTap: () {
                      BottomNavigationController bottomNavigationController =
                          Get.find<BottomNavigationController>();
                      bottomNavigationController.setIndex(1, 0);
                      Get.to(() => BottomNavigationBarScreen(
                            index: 1,
                          ));
                    },
                    isDark: isDark,
                  ),
                  PopularSearchWidget(
                    icon: Icons.live_tv,
                    color: Color.fromARGB(255, 235, 236, 221),
                    text: 'Live',
                    onTap: () {
                      Get.to(() => LiveAstrologerListScreen());
                    },
                    isDark: isDark,
                  ),
                  PopularSearchWidget(
                      icon: Icons.shopping_bag,
                      color: Color.fromARGB(255, 223, 240, 221),
                      text: 'Shopping',
                      onTap: () {
                        Get.to(() => AstromallScreen());
                      },isDark: isDark,)
                ]),
          ),
        ],
      ),
    );
  }
}
