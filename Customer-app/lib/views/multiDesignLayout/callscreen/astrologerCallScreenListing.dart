// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/utils_services.dart';
import 'package:astrodev_guru_customer/widget/commonCachedNetworkImage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import '../../../controllers/bottomNavigationController.dart';
import '../../../controllers/reviewController.dart';
import '../../../controllers/walletController.dart';
import '../../../utils/CornerBanner.dart';
import '../../../utils/images.dart';
import '../../astrologerProfile/astrologerProfile.dart';
import '../../callIntakeFormScreen.dart';

class Astrologercallscreenlisting extends StatefulWidget {
  final List astrologerList;
  Astrologercallscreenlisting({required this.astrologerList, Key? key})
      : super(key: key);

  @override
  State<Astrologercallscreenlisting> createState() =>
      _Astrologercallscreenlisting();
}

class _Astrologercallscreenlisting extends State<Astrologercallscreenlisting> {
  final walletController = Get.find<WalletController>();
  final bottomNavigationController = Get.find<BottomNavigationController>();
  final callScrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    paginateTask();
  }

  void paginateTask() {
    callScrollController.addListener(() async {
      if (callScrollController.position.pixels ==
              callScrollController.position.maxScrollExtent &&
          !bottomNavigationController.isAllDataLoaded) {
        bottomNavigationController.isMoreDataAvailable = true;
        bottomNavigationController.update();
        if (bottomNavigationController.selectedCatId == null ||
            bottomNavigationController.selectedCatId! == 0) {
          if (bottomNavigationController.isCallAstroDataLoadedOnce == false) {
            bottomNavigationController.isCallAstroDataLoadedOnce = true;
            bottomNavigationController.update();
            bottomNavigationController.getAstrologerList(
              skills: bottomNavigationController.skillFilterList,
              gender: bottomNavigationController.genderFilterList,
              language: bottomNavigationController.languageFilter,
              sortBy: bottomNavigationController.sortingFilter,
              isLazyLoading: true,
            );
            bottomNavigationController.isCallAstroDataLoadedOnce = false;
            bottomNavigationController.update();
          }
        } else {
          bottomNavigationController.astrologerList = [];
          bottomNavigationController.astrologerList.clear();
          bottomNavigationController.isAllDataLoaded = false;
          bottomNavigationController.update();
          bottomNavigationController.astroCat(
            id: bottomNavigationController.selectedCatId!,
            isLazyLoading: true,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: callScrollController,
      itemCount: widget.astrologerList.length,
      shrinkWrap: true,
      physics: AlwaysScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        bool isDark = Theme.of(context).brightness == Brightness.dark;
        Color mainTextColor = isDark ? Colors.white : Colors.black;
        Color subTextColor = isDark ? Colors.white70 : Colors.black54;

        return GestureDetector(
          onTap: () async {
            global.showOnlyLoaderDialog(context);
            await Future.wait<void>([
              Get.find<ReviewController>().getReviewData(
                widget.astrologerList[index].id,
              ),
              bottomNavigationController.getAstrologerbyId(
                widget.astrologerList[index].id,
              ),
            ]);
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
                          : primarylightColor.withValues(alpha: 0.5),
                      width: 0.5),
                ),
                margin: EdgeInsets.symmetric(vertical: 0.5.h, horizontal: 3.w),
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
                                  borderRadius: BorderRadius.circular(2.w),
                                  child: CommonCachedNetworkImage(
                                    height: 15.h,
                                    width: 13.h,
                                    imageUrl:
                                        '${widget.astrologerList[index].profileImage}',
                                  ),
                                ),
                              ),
                              GetBuilder<BottomNavigationController>(
                                builder: (bottomNavigationController) => widget
                                            .astrologerList[index].isBoosted ==
                                        Images.ISBOOSTED
                                    ? Positioned(
                                        left: 0,
                                        top: 0,
                                        child: CornerBanner(
                                          bannerPosition:
                                              CornerBannerPosition.topLeft,
                                          bannerColor: Colors.red.withOpacity(
                                            0.6,
                                          ),
                                          child: Text(
                                            "Boosted",
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ).tr(),
                                        ),
                                      )
                                    : SizedBox(),
                              ),
                              Positioned(
                                bottom: 0.5.h,
                                right: 0.5.h,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: widget.astrologerList[index]
                                                .callStatus ==
                                            "Online"
                                        ? Colors.green
                                        : widget.astrologerList[index]
                                                    .callStatus ==
                                                "Busy"
                                            ? Colors.orange
                                            : Colors.red,
                                    borderRadius: BorderRadius.circular(30.w),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    "${widget.astrologerList[index].callStatus}",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        WidgetSpan(
                                          child: Icon(CupertinoIcons.star,
                                              color: subTextColor, size: 15.sp),
                                        ),
                                        WidgetSpan(child: SizedBox(width: 5)),
                                        TextSpan(
                                          text: global.formatReviews(
                                              " ${widget.astrologerList[index].reviews.toString().split(".").first}"),
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: subTextColor,
                                              fontSize: 14.sp),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        ],
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        widget.astrologerList[index].name!
                                                    .length >
                                                16
                                            ? '${widget.astrologerList[index].name!.substring(0, 16)}..'
                                            : widget
                                                .astrologerList[index].name!,
                                        style: TextStyle(
                                            color: mainTextColor,
                                            fontSize: 17.sp,
                                            fontWeight: FontWeight.w700),
                                      ).tr(),
                                      SizedBox(
                                        width: 2.w,
                                      ),
                                      Icon(
                                        CupertinoIcons.checkmark_seal_fill,
                                        color: const Color(0xFF49AA4C),
                                        size: 18.sp,
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      widget.astrologerList[index].courseBadges
                                              .isEmpty
                                          ? SizedBox()
                                          : Image.asset(
                                              "assets/images/rewards.png",
                                              fit: BoxFit.contain,
                                              height: 2.5.h,
                                              width: 8.w,
                                            ),
                                    ],
                                  ),
                                ],
                              ),
                              widget.astrologerList[index].allSkill == ""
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
                                        Container(
                                          width: 47.w,
                                          child: Text(
                                            widget
                                                .astrologerList[index].allSkill
                                                .toString()
                                                .replaceAll(",", " • "),
                                            style: TextStyle(
                                                fontWeight: FontWeight.w400,
                                                color: subTextColor,
                                                fontSize: 15.sp),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ).tr(),
                                        ),
                                      ],
                                    ),
                              SizedBox(height: 5),
                              widget.astrologerList[index].languageKnown == ""
                                  ? const SizedBox()
                                  : Container(
                                      width: 50.w,
                                      child: Row(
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
                                          Flexible(
                                            child: Text(
                                              widget.astrologerList[index]
                                                  .languageKnown
                                                  .toString()
                                                  .replaceAll(",", " • "),
                                              style: Get.theme.primaryTextTheme
                                                  .bodySmall!
                                                  .copyWith(
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: subTextColor,
                                                      fontSize: 15.sp),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ).tr(),
                                          ),
                                        ],
                                      ),
                                    ),
                              SizedBox(height: 0.5.h),
                              Container(
                                width: 50.w,
                                child: Row(
                                  children: [
                                    Icon(
                                      CupertinoIcons.layers_alt_fill,
                                      size: 17.sp,
                                      color: subTextColor,
                                    ),
                                    SizedBox(width: 1.w),
                                    global.buildTranslatedText(
                                      'Experience : ${widget.astrologerList[index].experienceInYears} Years',
                                      Get.theme.primaryTextTheme.bodySmall!
                                          .copyWith(
                                              fontWeight: FontWeight.w400,
                                              color: subTextColor,
                                              fontSize: 15.sp),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 2.w,
                                      vertical: 0.4.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          CupertinoIcons.star_fill,
                                          color: Colors.white,
                                          size: 13.sp,
                                        ),
                                        SizedBox(width: 1.w),
                                        Text(
                                          double.parse(
                                            widget.astrologerList[index].rating
                                                .toString(),
                                          ).toStringAsFixed(1),
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 0.5.h),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      widget.astrologerList[index]
                                                  .isFreeAvailable ==
                                              true
                                          ? Text(
                                              'FREE',
                                              style: Get
                                                  .theme.textTheme.titleMedium!
                                                  .copyWith(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                                letterSpacing: 0,
                                                color: mainTextColor,
                                              ),
                                            ).tr()
                                          : widget.astrologerList[index]
                                                      .isDiscountedPrice !=
                                                  0
                                              ? (global.getSystemFlagValueForLogin(
                                                          global
                                                              .systemFlagNameList
                                                              .walletType) ==
                                                      "Wallet"
                                                  ? Text(
                                                      '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${widget.astrologerList[index].charge}/min',
                                                      style: TextStyle(
                                                        fontSize: 14.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: Colors.grey,
                                                        decorationColor:
                                                            Colors.red,
                                                        decoration:
                                                            TextDecoration
                                                                .lineThrough,
                                                      ),
                                                    )
                                                  : Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          ' ${widget.astrologerList[index].charge}',
                                                          style: TextStyle(
                                                            fontSize: 14.sp,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: Colors.grey,
                                                            decorationColor:
                                                                Colors.red,
                                                            decoration:
                                                                TextDecoration
                                                                    .lineThrough,
                                                            decorationThickness:
                                                                2,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          width: 0.4.w,
                                                        ),
                                                        Image.network(
                                                          global.getSystemFlagValueForLogin(
                                                              global
                                                                  .systemFlagNameList
                                                                  .coinIcon),
                                                          height: 1.2.h,
                                                          errorBuilder: (context,
                                                                  error,
                                                                  stackTrace) =>
                                                              Image.asset(
                                                            'assets/images/coin.png',
                                                            height: 1.2.h,
                                                          ),
                                                        ),
                                                        Text(
                                                          "/min",
                                                          style: TextStyle(
                                                            fontSize: 14.sp,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: Colors.grey,
                                                            decorationColor:
                                                                Colors.red,
                                                            decoration:
                                                                TextDecoration
                                                                    .lineThrough,
                                                            decorationThickness:
                                                                2,
                                                          ),
                                                        )
                                                      ],
                                                    ))
                                              : SizedBox(),
                                      SizedBox(
                                        width: 2.w,
                                      ),
                                      widget.astrologerList[index]
                                                  .isDiscountedPrice ==
                                              1
                                          ? (global.getSystemFlagValueForLogin(
                                                      global.systemFlagNameList
                                                          .walletType) ==
                                                  "Wallet"
                                              ? global.buildTranslatedText(
                                                  '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)}  ${widget.astrologerList[index].audio_discounted_rate}/min',
                                                  Get.theme.primaryTextTheme
                                                      .bodySmall!
                                                      .copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: subTextColor,
                                                  ),
                                                )
                                              : Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    global.buildTranslatedText(
                                                      '${widget.astrologerList[index].audio_discounted_rate}',
                                                      Get.theme.primaryTextTheme
                                                          .bodySmall!
                                                          .copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: subTextColor,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 0.4.w,
                                                    ),
                                                    Image.network(
                                                      global.getSystemFlagValueForLogin(
                                                          global
                                                              .systemFlagNameList
                                                              .coinIcon),
                                                      height: 1.2.h,
                                                      errorBuilder: (context,
                                                              error,
                                                              stackTrace) =>
                                                          Image.asset(
                                                        'assets/images/coin.png',
                                                        height: 1.2.h,
                                                      ),
                                                    ),
                                                    global.buildTranslatedText(
                                                      '/min',
                                                      Get.theme.primaryTextTheme
                                                          .bodySmall!
                                                          .copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: subTextColor,
                                                      ),
                                                    ),
                                                  ],
                                                ))
                                          : (global.getSystemFlagValueForLogin(
                                                      global.systemFlagNameList
                                                          .walletType) ==
                                                  "Wallet"
                                              ? global.buildTranslatedText(
                                                  '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)}${widget.astrologerList[index].charge}/min',
                                                  Get.theme.primaryTextTheme
                                                      .bodySmall!
                                                      .copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: subTextColor,
                                                  ),
                                                )
                                              : Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    global.buildTranslatedText(
                                                      '${widget.astrologerList[index].charge}',
                                                      Get.theme.primaryTextTheme
                                                          .bodySmall!
                                                          .copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: subTextColor,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 0.4.w,
                                                    ),
                                                    Image.network(
                                                      global.getSystemFlagValueForLogin(
                                                          global
                                                              .systemFlagNameList
                                                              .coinIcon),
                                                      height: 1.2.h,
                                                      errorBuilder: (context,
                                                              error,
                                                              stackTrace) =>
                                                          Image.asset(
                                                        'assets/images/coin.png',
                                                        height: 1.2.h,
                                                      ),
                                                    ),
                                                    global.buildTranslatedText(
                                                      '/min',
                                                      Get.theme.primaryTextTheme
                                                          .bodySmall!
                                                          .copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: subTextColor,
                                                      ),
                                                    ),
                                                  ],
                                                )),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.0.h),
                              IntrinsicHeight(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () async {
                                          bool isLogin = await global.isLogin();
                                          _logedIn(
                                            context,
                                            isLogin,
                                            index,
                                            true,
                                            (widget.astrologerList[index].isDiscountedPrice == 1 && widget.astrologerList[index].audio_discounted_rate != null && double.tryParse(widget.astrologerList[index].audio_discounted_rate.toString()) != null && double.parse(widget.astrologerList[index].audio_discounted_rate.toString()) > 0) ? widget.astrologerList[index].audio_discounted_rate : widget.astrologerList[index].charge,
                                          );
                                        },
                                        child: Container(
                                          height: 35,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: widget.astrologerList[index]
                                                        .call_sections
                                                        .toString() ==
                                                    "0"
                                                ? Colors.grey
                                                    .withValues(alpha: 0.5)
                                                : widget.astrologerList[index]
                                                            .callStatus ==
                                                        "Busy"
                                                    ? Colors.orange.shade100
                                                    : widget
                                                                .astrologerList[
                                                                    index]
                                                                .callStatus ==
                                                            "Offline"
                                                        ? Colors.red.shade100
                                                        : const Color(
                                                            0xFFFFF1CA),
                                            border: Border.all(
                                                color: widget
                                                            .astrologerList[
                                                                index]
                                                            .call_sections
                                                            .toString() ==
                                                        "0"
                                                    ? Colors.grey
                                                        .withValues(alpha: 0.5)
                                                    : widget
                                                                .astrologerList[
                                                                    index]
                                                                .callStatus ==
                                                            "Busy"
                                                        ? Colors.orangeAccent
                                                            .shade700
                                                        : widget
                                                                    .astrologerList[
                                                                        index]
                                                                    .callStatus ==
                                                                "Offline"
                                                            ? Colors.red
                                                            : Get.theme
                                                                .primaryColor,
                                                width: 1),
                                            borderRadius:
                                                BorderRadius.circular(18.sp),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                CupertinoIcons
                                                    .phone_fill_arrow_up_right,
                                                color: widget
                                                            .astrologerList[
                                                                index]
                                                            .call_sections
                                                            .toString() ==
                                                        "0"
                                                    ? Colors.grey
                                                    : widget
                                                                .astrologerList[
                                                                    index]
                                                                .callStatus ==
                                                            "Online"
                                                        ? Colors.green.shade700
                                                        : widget
                                                                    .astrologerList[
                                                                        index]
                                                                    .callStatus ==
                                                                "Busy"
                                                            ? Colors
                                                                .orangeAccent
                                                            : Colors.redAccent,
                                                size: 16.sp,
                                              ),
                                              SizedBox(width: 5),
                                              Text(
                                                widget.astrologerList[index]
                                                            .call_sections
                                                            .toString() ==
                                                        "0"
                                                    ? "Disabled"
                                                    : widget
                                                                .astrologerList[
                                                                    index]
                                                                .callStatus ==
                                                            "Online"
                                                        ? "Call"
                                                        : widget
                                                                    .astrologerList[
                                                                        index]
                                                                    .callStatus ==
                                                                "Busy"
                                                            ? "Busy"
                                                            : "Offline",
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    color: widget
                                                                .astrologerList[
                                                                    index]
                                                                .call_sections
                                                                .toString() ==
                                                            "0"
                                                        ? Colors.grey.shade600
                                                        : widget
                                                                    .astrologerList[
                                                                        index]
                                                                    .callStatus ==
                                                                "Online"
                                                            ? Colors
                                                                .green.shade700
                                                            : widget
                                                                        .astrologerList[
                                                                            index]
                                                                        .callStatus ==
                                                                    "Busy"
                                                                ? Colors
                                                                    .orangeAccent
                                                                : Colors
                                                                    .redAccent,
                                                    fontSize: 14.sp,
                                                    fontWeight:
                                                        FontWeight.w600),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () async {
                                          bool isLogin = await global.isLogin();
                                          _logedIn(
                                            context,
                                            isLogin,
                                            index,
                                            false,
                                            (widget.astrologerList[index].isDiscountedPrice == 1 && widget.astrologerList[index].video_discounted_rate != null && double.tryParse(widget.astrologerList[index].video_discounted_rate.toString()) != null && double.parse(widget.astrologerList[index].video_discounted_rate.toString()) > 0) ? widget.astrologerList[index].video_discounted_rate : widget.astrologerList[index].videoCallRate,
                                          );
                                        },
                                        child: Container(
                                          height: 35,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: widget.astrologerList[index]
                                                        .call_sections
                                                        .toString() ==
                                                    "0"
                                                ? Colors.grey
                                                    .withValues(alpha: 0.5)
                                                : widget.astrologerList[index]
                                                            .callStatus ==
                                                        "Busy"
                                                    ? Colors.orange.shade100
                                                    : widget
                                                                .astrologerList[
                                                                    index]
                                                                .callStatus ==
                                                            "Offline"
                                                        ? Colors.red.shade100
                                                        : const Color(
                                                            0xFFFFF1CA),
                                            border: Border.all(
                                                color: widget
                                                            .astrologerList[
                                                                index]
                                                            .call_sections
                                                            .toString() ==
                                                        "0"
                                                    ? Colors.grey
                                                        .withValues(alpha: 0.5)
                                                    : widget
                                                                .astrologerList[
                                                                    index]
                                                                .callStatus ==
                                                            "Busy"
                                                        ? Colors.orangeAccent
                                                            .shade700
                                                        : widget
                                                                    .astrologerList[
                                                                        index]
                                                                    .callStatus ==
                                                                "Offline"
                                                            ? Colors.red
                                                            : Get.theme
                                                                .primaryColor,
                                                width: 1),
                                            borderRadius:
                                                BorderRadius.circular(18.sp),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                CupertinoIcons
                                                    .video_camera_solid,
                                                color: widget
                                                            .astrologerList[
                                                                index]
                                                            .call_sections
                                                            .toString() ==
                                                        "0"
                                                    ? Colors.grey
                                                    : widget
                                                                .astrologerList[
                                                                    index]
                                                                .callStatus ==
                                                            "Online"
                                                        ? Colors.green.shade700
                                                        : widget
                                                                    .astrologerList[
                                                                        index]
                                                                    .callStatus ==
                                                                "Busy"
                                                            ? Colors
                                                                .orangeAccent
                                                            : Colors.redAccent,
                                                size: 16.sp,
                                              ),
                                              SizedBox(width: 5),
                                              Text(
                                                widget.astrologerList[index]
                                                            .call_sections
                                                            .toString() ==
                                                        "0"
                                                    ? "Disabled"
                                                    : widget
                                                                .astrologerList[
                                                                    index]
                                                                .callStatus ==
                                                            "Online"
                                                        ? "Video"
                                                        : widget
                                                                    .astrologerList[
                                                                        index]
                                                                    .callStatus ==
                                                                "Busy"
                                                            ? "Busy"
                                                            : "Offline",
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    color: widget
                                                                .astrologerList[
                                                                    index]
                                                                .call_sections
                                                                .toString() ==
                                                            "0"
                                                        ? Colors.grey.shade600
                                                        : widget
                                                                    .astrologerList[
                                                                        index]
                                                                    .callStatus ==
                                                                "Online"
                                                            ? Colors
                                                                .green.shade700
                                                            : widget
                                                                        .astrologerList[
                                                                            index]
                                                                        .callStatus ==
                                                                    "Busy"
                                                                ? Colors
                                                                    .orangeAccent
                                                                : Colors
                                                                    .redAccent,
                                                    fontSize: 14.sp,
                                                    fontWeight:
                                                        FontWeight.w600),
                                              ),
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
            ],
          ),
        );
      },
    );
  }

  void _logedIn(context, isLogin, index, audio, dynamic charge) async {
    if (isLogin) {
      if (widget.astrologerList[index].call_sections.toString() == "0") {
        AppServices.showMaterialBanner(
            context: context,
            message: 'Call service is currently disabled by admin');
      } else if (widget.astrologerList[index].callStatus == "Offline") {
        AppServices.showMaterialBanner(
            context: context,
            message:
                '${widget.astrologerList[index].name} is currently offline');
      } else {
        await showCallBottomSheet(
          context: context,
          audio: audio,
          onInstantCall: () async {
            await Future.wait<void>([
              bottomNavigationController.getAstrologerbyId(
                widget.astrologerList[index].id,
              ),
              global.splashController.getCurrentUserData(),
            ]);
            if (double.parse(charge.toString()) * 5.0 <=
                    double.parse(
                      (global.splashController.currentUser!.walletAmount ?? 0)
                          .toString(),
                    ) ||
                widget.astrologerList[index].isFreeAvailable == true) {
              await bottomNavigationController.checkAlreadyInReqForCall(
                widget.astrologerList[index].id,
              );
              if (bottomNavigationController.isUserAlreadyInCallReq == false) {
                if (widget.astrologerList[index].callStatus == "Online") {
                  global.showOnlyLoaderDialog(context);

                  await Get.to(
                    () => CallIntakeFormScreen(
                      astrologerProfile:
                          widget.astrologerList[index].profileImage,
                      type: audio ? "Call" : "Videocall",
                      astrologerId: widget.astrologerList[index].id,
                      astrologerName: widget.astrologerList[index].name,
                      isFreeAvailable:
                          widget.astrologerList[index].isFreeAvailable,
                      rate: audio
                          ? widget.astrologerList[index].charge.toString()
                          : widget.astrologerList[index].videoCallRate
                              .toString(),
                    ),
                  );

                  global.hideLoader();
                } else if (widget.astrologerList[index].callStatus == "Busy" ||
                    widget.astrologerList[index].callStatus == "Wait Time") {
                  bottomNavigationController.dialogForJoinInWaitList(
                    context,
                    widget.astrologerList[index].name,
                    true,
                    charge.toString(),
                    widget.astrologerList[index].profileImage,
                  );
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
                  '${widget.astrologerList[index].name}',
                  walletController.payment,
                  "Call");
            }
          },
          onSchedule: () async {
            await Future.wait<void>([
              bottomNavigationController.getAstrologerbyId(
                widget.astrologerList[index].id,
              ),
              global.splashController.getCurrentUserData(),
            ]);
            if (double.parse(charge.toString()) * 5.0 <=
                    double.parse(
                      (global.splashController.currentUser!.walletAmount ?? 0)
                          .toString(),
                    ) ||
                widget.astrologerList[index].isFreeAvailable == true) {
              await bottomNavigationController.checkAlreadyInReqForCall(
                widget.astrologerList[index].id,
              );
              if (bottomNavigationController.isUserAlreadyInCallReq == false) {
                if (widget.astrologerList[index].callStatus == "Online") {
                  global.showOnlyLoaderDialog(context);

                  await Get.to(
                    () => CallIntakeFormScreen(
                      astrologerProfile:
                          widget.astrologerList[index].profileImage,
                      type: audio ? "Call" : "Videocall",
                      bookingType: 'schedule',
                      astrologerId: widget.astrologerList[index].id,
                      astrologerName: widget.astrologerList[index].name,
                      isFreeAvailable:
                          widget.astrologerList[index].isFreeAvailable,
                      rate: audio
                          ? widget.astrologerList[index].charge.toString()
                          : widget.astrologerList[index].videoCallRate
                              .toString(),
                    ),
                  );

                  global.hideLoader();
                } else if (widget.astrologerList[index].callStatus ==
                        "Offline" ||
                    widget.astrologerList[index].callStatus == "Busy" ||
                    widget.astrologerList[index].callStatus == "Wait Time") {
                  bottomNavigationController.dialogForJoinInWaitList(
                    context,
                    widget.astrologerList[index].name,
                    true,
                    charge.toString(),
                    widget.astrologerList[index].profileImage,
                  );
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
                  '${widget.astrologerList[index].name}',
                  walletController.payment,
                  "Call");
            }
          },
        );
      }
    }
  }

  Future<void> showCallBottomSheet({
    required BuildContext context,
    required Function onInstantCall,
    required bool audio,
    required Function() onSchedule,
  }) async {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? scaffoldDarkColor : scaffoldLightColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 4,
                  width: 50,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Text(
                  "Choose an option",
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 45,
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.w),
                    ),
                    color: Colors.lightBlue,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () async {
                        Navigator.pop(context);
                        await onInstantCall();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 5, horizontal: 12),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.flash_on,
                                  color: Colors.white, size: 22),
                              const SizedBox(width: 8),
                              Text(
                                audio
                                    ? "Instant Audio Call"
                                    : "Instant Video Call",
                                style: Get.textTheme.titleMedium!.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ✅ Schedule Appointment button (old design)
                SizedBox(
                  height: 45,
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.w),
                    ),
                    color: Colors.green,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () async {
                        Navigator.pop(context);

                        await onSchedule();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 5, horizontal: 12),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_today,
                                  color: Colors.white, size: 22),
                              const SizedBox(width: 8),
                              Text(
                                "Schedule Appointment",
                                style: Get.textTheme.titleMedium!.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
