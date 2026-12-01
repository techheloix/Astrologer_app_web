import 'package:astrodev_guru_customer/controllers/homeController.dart';
import 'package:astrodev_guru_customer/widget/share_btn_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../../utils/images.dart';
import '../../widget/commonAppbar.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/utils/AppColors.dart';

class AstrologyBlogDetailScreen extends StatelessWidget {
  final String title;
  final String description;
  final String image;
  final String extension;
  final VideoPlayerController? controller;
  final VoidCallback? ontap;
  const AstrologyBlogDetailScreen(
      {Key? key,
      this.ontap,
      this.controller,
      required this.extension,
      required this.title,
      required this.description,
      required this.image})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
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
        title: Text('Astrology Blog').tr(),
        actions: [
          ShareButtonWidget(
            onShare: () {
              global.commonShareMethod(title: title);
            },
          ),
          SizedBox(width: 10)
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    color: isDark ? Colors.white : Colors.black),
              ).tr(),
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: image == ""
                      ? Image.asset(
                          Images.blog,
                          height: 230,
                          width: MediaQuery.of(context).size.width,
                          fit: BoxFit.fill,
                        )
                      : extension == "mp4" || extension == 'gif'
                          ? GetBuilder<HomeController>(
                              builder: (homeController) {
                              return Column(
                                children: [
                                  Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: SizedBox(
                                          height: 230,
                                          width: Get.width,
                                          child: VideoPlayer(controller!),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          homeController
                                              .blogplayPauseVideo(controller!);
                                        },
                                        child: Icon(
                                          controller!.value.isPlaying
                                              ? Icons.pause
                                              : Icons.play_arrow,
                                          size: 40,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  VideoProgressIndicator(
                                    controller!,
                                    allowScrubbing: true,
                                    colors: const VideoProgressColors(
                                        backgroundColor: Colors.grey,
                                        playedColor: Colors.red),
                                  )
                                ],
                              );
                            })
                          : CachedNetworkImage(
                              imageUrl: global.buildImageUrl(image),
                              imageBuilder: (context, imageProvider) =>
                                  Image.network(
                                image,
                                height: 230,
                                width: MediaQuery.of(context).size.width,
                              ),
                              placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator()),
                              errorWidget: (context, url, error) => Image.asset(
                                Images.blog,
                                height: 230,
                                width: MediaQuery.of(context).size.width,
                                fit: BoxFit.fill,
                              ),
                            ),
                ),
              ),
              Padding(
                  padding: const EdgeInsets.only(top: 20.0, bottom: 8.0),
                  child: FutureBuilder(
                    future: global.showHtml(
                      html: description,
                      style: {
                        "body": Style(
                            color: isDark ? Colors.white70 : Colors.black87),
                      },
                    ),
                    builder: (context, snapshot) {
                      return snapshot.data ?? const SizedBox();
                    },
                  ))
            ],
          ),
        ),
      ),
    );
  }
}
