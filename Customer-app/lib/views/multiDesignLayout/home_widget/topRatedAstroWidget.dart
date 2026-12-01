import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import 'package:astrodev_guru_customer/controllers/reviewController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/CornerBanner.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/CustomText.dart';
import 'package:astrodev_guru_customer/views/astrologerProfile/astrologerProfile.dart';
import 'package:astrodev_guru_customer/views/chatScreen.dart';
import 'package:astrodev_guru_customer/widget/commonCachedNetworkImage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class TopRatedAstrologersWidget extends StatelessWidget {
  final BottomNavigationController bottomNavigationController;
  const TopRatedAstrologersWidget(
      {super.key, required this.bottomNavigationController});

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GetBuilder<BottomNavigationController>(
        builder: (bottomNavigationController) {
      if (bottomNavigationController.topRatedAstrologerList.isEmpty) {
        return const SizedBox.shrink();
      }
      return Container(
        margin: EdgeInsets.only(top: 4.w),
        padding: EdgeInsets.fromLTRB(4.w, 2.w, 4.w, 2.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Top Rated astrologers',
                  style: Get.theme.primaryTextTheme.titleMedium!
                      .copyWith(fontWeight: FontWeight.w500),
                ).tr(),
                GestureDetector(
                  onTap: () {
                    bottomNavigationController.persistentTabController!
                        .jumpToTab(1);
                  },
                  child: Text(
                    'View All',
                    style: Get.theme.primaryTextTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.w400,
                      color: primarylightColor,
                    ),
                  ).tr(),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Container(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount:
                    bottomNavigationController.topRatedAstrologerList.length >
                            5
                        ? 5
                        : bottomNavigationController
                            .topRatedAstrologerList.length,
                itemBuilder: (context, index) {
                  final astrologer = bottomNavigationController
                      .topRatedAstrologerList[index];
                  final isOffline = astrologer.callStatus == "Offline" &&
                      astrologer.chatStatus == "Offline";
                  final isBusy = astrologer.callStatus == "Busy";

                  return InkWell(
                    onTap: () async {
                      Get.find<ReviewController>()
                          .getReviewData(astrologer.id!);
                      global.showOnlyLoaderDialog(context);
                      await bottomNavigationController
                          .getAstrologerbyId(astrologer.id!);
                      global.hideLoader();
                      await Get.to(() => AstrologerProfile(index: index));
                    },
                    child: Container(
                      margin: EdgeInsets.only(bottom: 1.5.h),
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: isDark ? darkCardColor : lightCardColor,
                        border: Border.all(
                            color: isDark
                                ? darkBorderColor
                                : primarylightColor.withValues(alpha: 0.5),
                            width: 0.5),
                        borderRadius: BorderRadius.circular(4.w),
                      ),
                      child: Stack(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  CommonCachedNetworkImage(
                                    height: 100,
                                    width: 100,
                                    borderRadius: 3.w,
                                    imageUrl: global.buildImageUrl(
                                        '${astrologer.profileImage}'),
                                  ),
                                  Positioned(
                                    right: 2,
                                    bottom: 2,
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isOffline
                                            ? Colors.red
                                            : isBusy
                                                ? Colors.orange
                                                : Colors.green,
                                        border: Border.all(
                                            color: Colors.white, width: 2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(width: 3.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      text: astrologer.name ?? '',
                                      fontWeight: FontWeight.w700,
                                      fontsize: 17.sp,
                                      maxLine: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 0.3.h),
                                    CustomText(
                                      text: astrologer.astrologerCategory ?? '',
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade500,
                                      fontsize: 15.sp,
                                      maxLine: 1,
                                    ),
                                    SizedBox(height: 0.6.h),
                                    CustomText(
                                      text:
                                          "${astrologer.experienceInYears}+ Years | ${astrologer.languageKnown}",
                                      fontWeight: FontWeight.w500,
                                      fontsize: 15.sp,
                                      color: Colors.grey.shade500,
                                      maxLine: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 0.8.h),
                                    Divider(
                                        height: 3,
                                        thickness: 0.5,
                                        color: isDark
                                            ? Colors.grey.shade800
                                            : Colors.grey.shade200),
                                    SizedBox(height: 0.8.h),
                                    Padding(
                                      padding: EdgeInsets.only(right: 2.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 2.w,
                                                vertical: 0.5.h),
                                            decoration: BoxDecoration(
                                                color: Colors.green,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        30.w)),
                                            child: Row(
                                              children: [
                                                Icon(Icons.star,
                                                    color: Colors.white,
                                                    size: 15.sp),
                                                SizedBox(width: 1.w),
                                                CustomText(
                                                  text: astrologer.rating == 0.0
                                                      ? "4.5"
                                                      : astrologer.rating!
                                                          .toStringAsFixed(1),
                                                  fontWeight: FontWeight.w600,
                                                  fontsize: 13.sp,
                                                  color: Colors.white,
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(width: 1.w),
                                          CustomText(
                                            text: global.formatReviews(
                                                astrologer.reviews
                                                    .toString()
                                                    .split('.')
                                                    .first),
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey,
                                            fontsize: 15.sp,
                                          ),
                                          SizedBox(width: 1.w),
                                          CustomText(
                                            text: '₹${astrologer.charge}/Min',
                                            fontWeight: FontWeight.w700,
                                            fontsize: 15.sp,
                                            color: isDark
                                                ? Colors.white
                                                : primarylightColor,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // ---- Price ----
                            ],
                          ),

                          // ---- Boosted ribbon (unchanged behavior) ----
                          if (astrologer.isBoosted == Images.ISBOOSTED)
                            Positioned(
                              left: 0,
                              top: 0,
                              child: CornerBanner(
                                bannerPosition: CornerBannerPosition.topLeft,
                                bannerColor: Colors.red,
                                child: Text(
                                  "Boosted",
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    });
  }
}
