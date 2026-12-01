import 'package:astrodev_guru_customer/controllers/reviewController.dart';
import 'package:astrodev_guru_customer/controllers/splashController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/widget/share_btn_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../utils/images.dart';
import 'newsReadMoreScreen.dart';

// ignore: must_be_immutable
class BlogScreen extends StatelessWidget {
  final String link;
  final String title;
  final String? videoTitle;
  final String? date;
  final String? banner;
  final String? longdescription;
  final YoutubePlayerController? controller;
  BlogScreen(
      {super.key,
      required this.link,
      this.controller,
      this.title = 'News',
      this.date,
      this.banner,
      this.longdescription,
      this.videoTitle});
  final ReviewController reviewController = Get.find<ReviewController>();
  SplashController splashController = Get.find<SplashController>();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
          title: Text(
            'Astrology $title',
          ).tr(),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(
              height: 1,
              thickness: 0.5,
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
            ),
          ),
          actions: [
            ShareButtonWidget(onShare: () {
              splashController.createAstrologerShareLink();
            }),
            SizedBox(width: 10)
          ]),
      body: title == "News"
          ? SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Article Image
                      ClipRRect(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(15)),
                        child: Image.network(
                          banner.toString(),
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // HTML Description
                            Html(
                              data: videoTitle.toString(),
                              style: {
                                "p": Style(
                                    fontSize: FontSize(14),
                                    color: isDark
                                        ? textDarkColor
                                        : Colors.black54),
                              },
                            ),

                            SizedBox(height: 15),

                            // Read More Button
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          Newsreadmorescreen(link: link),
                                    ),
                                  );
                                },
                                child: Text("Read More"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    child: Center(
                      child: YoutubePlayer(
                        aspectRatio: 16 / 13,
                        controller: controller!,
                        showVideoProgressIndicator: true,
                        progressColors: ProgressBarColors(
                          playedColor: Colors.red,
                          handleColor: Colors.grey,
                        ),
                        bottomActions: [
                          CurrentPosition(),
                          ProgressBar(
                            isExpanded: true,
                          ),
                          RemainingDuration(),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: Get.width * 0.5,
                              child: Text(
                                '$videoTitle',
                                style: TextStyle(
                                    color:
                                        isDark ? textDarkColor : Colors.black,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 20),
                              ).tr(),
                            ),
                            Text(
                              '$date',
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                  color: isDark ? textDarkColor : Colors.black,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16.sp),
                            ),
                          ],
                        ),
                        Html(
                          data: longdescription.toString(),
                          style: {
                            "p": Style(
                                fontSize: FontSize(14),
                                color: isDark ? textDarkColor : Colors.black54),
                          },
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
    );
  }
}
