import 'package:astrodev_guru_customer/controllers/homeController.dart';
import 'package:astrodev_guru_customer/views/multiDesignLayout/home_widget/title_header_widgets.dart';
import 'package:astrodev_guru_customer/widget/videoPlayerWidget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class BehindTheSceneWidget extends StatelessWidget {
  const BehindTheSceneWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(builder: (homeController) {
      return Container(
        padding: EdgeInsets.fromLTRB(3.w, 2.w, 3.w, 0.w),
        margin: EdgeInsets.only(top: 4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeaderTitle(title: 'Your Brand Story'),
            SizedBox(height: 10),
            Container(
              height: 22.h,
              width: Get.width,
              padding: EdgeInsets.all(2.w),
              child: homeController.videoPlayerController != null &&
                      homeController.videoPlayerController!.value.isInitialized
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AspectRatio(
                        aspectRatio: homeController
                            .videoPlayerController!.value.aspectRatio,
                        child: VideoPlayerWidget(
                          controller: homeController.videoPlayerController!,
                        ),
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(),
                    ),
            ),
          ],
        ),
      );
    });
  }
}
