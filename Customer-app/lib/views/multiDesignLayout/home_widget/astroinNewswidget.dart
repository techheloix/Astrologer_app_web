import 'package:astrodev_guru_customer/controllers/homeController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/views/astrologerNews.dart';
import 'package:astrodev_guru_customer/views/blog_screen.dart';
import 'package:astrodev_guru_customer/widget/commonCachedNetworkImage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class AstroInNewsWidget extends StatelessWidget {
  const AstroInNewsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GetBuilder<HomeController>(builder: (homeController) {
      if (homeController.astroNews.isEmpty) {
        return const SizedBox();
      }

      return Container(
        padding: EdgeInsets.fromLTRB(4.w, 2.w, 4.w, 0.w),
        margin: EdgeInsets.only(top: 4.w),
        height: 25.h,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${global.getSystemFlagValueForLogin(global.systemFlagNameList.appName)} in News',
                    style: Get.theme.primaryTextTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ).tr(),
                  GestureDetector(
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
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: homeController.astroNews.length,
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final news = homeController.astroNews[index];
                  return GestureDetector(
                    onTap: () {
                      Get.to(() => BlogScreen(
                            link: news.link,
                            videoTitle: news.description,
                            banner: news.bannerImage,
                            date: news.newsDate.toString(),
                          ));
                    },
                    child: Container(
                      width: 190,
                      margin: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          color: isDark ? darkCardColor : Colors.white,
                          borderRadius: BorderRadius.circular(3.w),
                          border: Border.all(
                              color: isDark
                                  ? darkBorderColor
                                  : Colors.grey.shade300,
                              width: 0.5)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Banner image
                          Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(2.w),
                                  topRight: Radius.circular(2.w),
                                ),
                                child: CommonCachedNetworkImage(
                                  height: 110,
                                  width: Get.width,
                                  borderRadius: 0,
                                  imageUrl: '${news.bannerImage}',
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 3.w, vertical: 5),
                                color: Colors.black54,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      news.channel,
                                      style: Get.theme.textTheme.titleMedium!
                                          .copyWith(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: isDark
                                            ? textDarkColor
                                            : Colors.white,
                                      ),
                                    ).tr(),
                                    Text(
                                      DateFormat("MMM d, yyyy").format(
                                        DateTime.parse(
                                            news.newsDate.toString()),
                                      ),
                                      style: Get.theme.textTheme.titleMedium!
                                          .copyWith(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: Html(
                              data: news.description.trim(),
                              style: {
                                "body": Style(
                                  margin: Margins.zero,
                                  padding: HtmlPaddings.zero,
                                  fontSize: FontSize(14.sp),
                                  fontWeight: FontWeight.w500,
                                  maxLines: 2,
                                  textOverflow: TextOverflow.ellipsis,
                                  color: isDark
                                      ? textDarkColor
                                      : Get.theme.textTheme.titleMedium?.color,
                                ),
                                "p": Style(
                                  margin: Margins.zero,
                                  padding: HtmlPaddings.zero,
                                ),
                              },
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
