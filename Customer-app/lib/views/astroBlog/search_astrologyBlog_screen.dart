// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:astrodev_guru_customer/controllers/astrologyBlogController.dart';
import 'package:astrodev_guru_customer/controllers/homeController.dart';
import 'package:astrodev_guru_customer/views/astroBlog/astrologyDetailScreen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/utils/AppColors.dart';

import '../../model/home_Model.dart';
import '../../utils/images.dart';

class SearchAstrologyBlogScreen extends StatelessWidget {
  SearchAstrologyBlogScreen({Key? key}) : super(key: key);
  final BlogController blogController = Get.find<BlogController>();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return WillPopScope(
      onWillPop: () async {
        blogController.astrologySearchBlogs = <Blog>[];
        blogController.searchTextController.clear();
        blogController.update();
        return true;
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
          title: GetBuilder<BlogController>(builder: (blogcontroller) {
            return SizedBox(
              height: 38,
              child: TextField(
                autofocus: true,
                style: TextStyle(
                    color: isDark ? Colors.white : Colors.black, fontSize: 15),
                cursorColor:
                    isDark ? primarylightColor : Get.theme.primaryColor,
                onChanged: (value) async {
                  if (value.length > 2) {
                    global.showOnlyLoaderDialog(context);
                    blogController.searchString =
                        blogController.searchTextController.text;
                    blogController.astrologySearchBlogs = [];
                    blogController.astrologySearchBlogs.clear();
                    blogController.isAllDataLoadedForSearch = false;
                    blogController.update();
                    await blogController.getAstrologyBlog(
                        blogController.searchTextController.text, false);
                    global.hideLoader();
                  }
                },
                controller: blogcontroller.searchTextController,
                decoration: InputDecoration(
                  hintText: 'Search by Blog Title',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black45,
                    fontSize: 14,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  filled: true,
                  fillColor: isDark ? scaffoldDarkColor : Colors.grey.shade100,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                      color: isDark ? darkBorderColor : Colors.grey.shade300,
                      width: 0.8,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                      color: isDark ? darkBorderColor : Get.theme.primaryColor,
                      width: 1.0,
                    ),
                  ),
                ),
              ),
            );
          }),
          actions: [
            GetBuilder<BlogController>(builder: (blogController) {
              return IconButton(
                  onPressed: () async {
                    global.showOnlyLoaderDialog(context);
                    blogController.searchString =
                        blogController.searchTextController.text;
                    blogController.astrologySearchBlogs = [];
                    blogController.astrologySearchBlogs.clear();
                    blogController.isAllDataLoadedForSearch = false;
                    blogController.update();
                    await blogController.getAstrologyBlog(
                        blogController.searchTextController.text, false);
                    global.hideLoader();
                  },
                  icon: Icon(
                    Icons.search,
                    color: isDark ? Colors.white : Get.theme.iconTheme.color,
                  ));
            })
          ],
        ),
        body: GetBuilder<BlogController>(builder: (blogController) {
          return blogController.astrologySearchBlogs.isEmpty
              ? Center(
                  child: Text(
                    'Blogs not found',
                    style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black87),
                  ).tr(),
                )
              : ListView.builder(
                  itemCount: blogController.astrologySearchBlogs.length,
                  controller: blogController.blogSearchScrollController,
                  itemBuilder: (BuildContext ctx, index) {
                    return GestureDetector(
                      onTap: () async {
                        HomeController homeController =
                            Get.find<HomeController>();
                        global.showOnlyLoaderDialog(context);
                        await homeController.incrementBlogViewer(
                            blogController.astrologySearchBlogs[index].id);
                        homeController.homeBlogVideo(blogController
                            .astrologySearchBlogs[index].blogImage);
                        global.hideLoader();
                        Get.to(() => AstrologyBlogDetailScreen(
                              image:
                                  "${blogController.astrologySearchBlogs[index].blogImage}",
                              title: blogController
                                  .astrologySearchBlogs[index].title,
                              description: blogController
                                  .astrologySearchBlogs[index].description!,
                              extension: blogController
                                  .astrologySearchBlogs[index].extension!,
                              controller:
                                  homeController.homeVideoPlayerController,
                            ));
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Card(
                            color: isDark ? darkCardColor : Colors.white,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isDark
                                    ? darkBorderColor
                                    : Colors.grey.shade200,
                                width: 0.5,
                              ),
                            ),
                            elevation: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(12),
                                          topRight: Radius.circular(12)),
                                      child: blogController
                                                  .astrologySearchBlogs[index]
                                                  .blogImage ==
                                              ""
                                          ? Image.asset(
                                              Images.blog,
                                              height: 180,
                                              width: MediaQuery.of(context)
                                                  .size
                                                  .width,
                                              fit: BoxFit.cover,
                                            )
                                          : blogController
                                                          .astrologySearchBlogs[
                                                              index]
                                                          .extension ==
                                                      'mp4' ||
                                                  blogController
                                                          .astrologySearchBlogs[
                                                              index]
                                                          .extension ==
                                                      'gif'
                                              ? Stack(
                                                  alignment: Alignment.center,
                                                  children: [
                                                    CachedNetworkImage(
                                                      imageUrl:
                                                          global.buildImageUrl(
                                                              '${blogController.astrologySearchBlogs[index].previewImage}'),
                                                      imageBuilder: (context,
                                                              imageProvider) =>
                                                          Container(
                                                        height: 180,
                                                        width: Get.width,
                                                        decoration:
                                                            BoxDecoration(
                                                          image:
                                                              DecorationImage(
                                                            fit: BoxFit.cover,
                                                            image:
                                                                imageProvider,
                                                          ),
                                                        ),
                                                      ),
                                                      placeholder: (context,
                                                              url) =>
                                                          const Center(
                                                              child:
                                                                  CircularProgressIndicator()),
                                                      errorWidget: (context,
                                                              url, error) =>
                                                          Image.asset(
                                                        Images.blog,
                                                        height: 180,
                                                        width: Get.width,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                    Container(
                                                      decoration:
                                                          const BoxDecoration(
                                                        color: Colors.black26,
                                                        shape: BoxShape.circle,
                                                      ),
                                                      padding:
                                                          const EdgeInsets.all(
                                                              4),
                                                      child: const Icon(
                                                        Icons.play_circle_fill,
                                                        size: 50,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : CachedNetworkImage(
                                                  imageUrl: global.buildImageUrl(
                                                      '${blogController.astrologySearchBlogs[index].blogImage}'),
                                                  imageBuilder: (context,
                                                          imageProvider) =>
                                                      Image.network(
                                                    "${blogController.astrologySearchBlogs[index].blogImage}",
                                                    height: 180,
                                                    width:
                                                        MediaQuery.of(context)
                                                            .size
                                                            .width,
                                                    fit: BoxFit.cover,
                                                  ),
                                                  placeholder: (context, url) =>
                                                      const Center(
                                                          child:
                                                              CircularProgressIndicator()),
                                                  errorWidget:
                                                      (context, url, error) =>
                                                          Image.asset(
                                                    Images.blog,
                                                    height: 180,
                                                    width:
                                                        MediaQuery.of(context)
                                                            .size
                                                            .width,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.6),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.visibility_outlined,
                                              size: 16,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              "${blogController.astrologySearchBlogs[index].viewer}",
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.white),
                                            )
                                          ],
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        blogController
                                            .astrologySearchBlogs[index].title,
                                        style: Get.theme.textTheme.titleMedium!
                                            .copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black87,
                                          height: 1.3,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.start,
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.person_outline_rounded,
                                                size: 14,
                                                color: isDark
                                                    ? Colors.white60
                                                    : Colors.grey.shade600,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                blogController
                                                    .astrologySearchBlogs[index]
                                                    .author,
                                                style: Get
                                                    .theme.textTheme.bodySmall!
                                                    .copyWith(
                                                  color: isDark
                                                      ? Colors.white60
                                                      : Colors.grey.shade600,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.calendar_today_rounded,
                                                size: 12,
                                                color: isDark
                                                    ? Colors.white60
                                                    : Colors.grey.shade600,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                "${DateFormat("MMM d, yyyy").format(DateTime.parse(blogController.astrologySearchBlogs[index].createdAt))}",
                                                style: Get
                                                    .theme.textTheme.bodySmall!
                                                    .copyWith(
                                                  color: isDark
                                                      ? Colors.white60
                                                      : Colors.grey.shade600,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          blogController.isMoreDataAvailableForSearch == true &&
                                  !blogController.isAllDataLoadedForSearch &&
                                  blogController.astrologySearchBlogs.length -
                                          1 ==
                                      index
                              ? const CircularProgressIndicator()
                              : const SizedBox(),
                          const SizedBox(
                            height: 20,
                          ),
                        ],
                      ),
                    );
                  });
        }),
      ),
    );
  }
}
