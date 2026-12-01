import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../model/RecommendedPujaListModel.dart';
import 'recaddpoojadeliveryaddress.dart';

class RecPackagedetailscreen extends StatefulWidget {
  final RecommendedPujaListModel poojadetail;
  const RecPackagedetailscreen({
    super.key,
    required this.poojadetail,
  });

  @override
  State<RecPackagedetailscreen> createState() => _PackagedetailscreenState();
}

class _PackagedetailscreenState extends State<RecPackagedetailscreen> {
  CarouselSliderController carouselController = CarouselSliderController();
  int _currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 4.h),
          Stack(
            children: [
              CarouselSlider(
                carouselController: carouselController,
                options: CarouselOptions(
                  height: 42.h,
                  autoPlay: false,
                  enlargeCenterPage: true,
                  enlargeFactor: 0.3,
                  enableInfiniteScroll: false,
                  viewportFraction: 0.7,
                  onPageChanged: (index, reason) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                ),
                items:
                    widget.poojadetail.packages!.asMap().entries.map((entry) {
                  int index = entry.key;

                  return Builder(
                    builder: (BuildContext context) {
                      return Container(
                          width: MediaQuery.of(context).size.width,
                          child: _buildPackgeWidget(index));
                    },
                  );
                }).toList(),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 4.h,
                child: Container(
                  alignment: Alignment.center,
                  width: 100.w,
                  child: AnimatedSmoothIndicator(
                    activeIndex: _currentIndex,
                    count: widget.poojadetail.packages!.length,
                    effect: WormEffect(
                      dotHeight: 10.0,
                      dotWidth: 10.0,
                      activeDotColor: Colors.blue,
                      dotColor: Colors.grey,
                    ),
                    onDotClicked: (index) {
                      carouselController.animateToPage(index);
                    },
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    ));
  }

  Widget _buildbooknowwidget(int position) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 100.w,
      height: 5.h,
      child: ElevatedButton(
        onPressed: () {
          Get.to(
            () => RecAddPoojaDeliveryAddress(
              selectedpackage: widget.poojadetail.packages![position],
              poojadetail: widget.poojadetail,
              index: position,
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? primarylightColor : Get.theme.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          'Book Now',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ).tr(),
      ),
    );
  }

  Column _buildPackagedetailswidget(int index) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: List.generate(1, (descriptionIndex) {
        return Column(
          children: [
            Container(
                padding: EdgeInsets.all(2.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FaIcon(
                      FontAwesomeIcons.handPointRight,
                      size: 18.sp,
                      color:
                          isDark ? primarylightColor : Get.theme.primaryColor,
                    ),
                    SizedBox(width: 2.w),
                    Flexible(
                      child: Text(
                        '${widget.poojadetail.packages![index].description![descriptionIndex]}',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: isDark ? Colors.white70 : Colors.black,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 3,
                      ),
                    ),
                  ],
                )),
            SizedBox(height: 1.w),
          ],
        );
      }),
    );
  }

  Widget _buildPackgeWidget(int index) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        width: 80.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            border: Border.all(
                color: isDark
                    ? Colors.orange.shade900.withValues(alpha: 0.4)
                    : Colors.orange.shade100),
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: isDark
                  ? [
                      const Color(0xFF2D1F18),
                      darkCardColor,
                    ]
                  : [
                      const Color(0xFFFEF0E2),
                      Colors.white,
                    ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            )),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.poojadetail.pujaImages != null &&
                widget.poojadetail.pujaImages!.isNotEmpty)
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: CachedNetworkImage(
                  imageUrl: global
                      .buildImageUrl("${widget.poojadetail.pujaImages![0]}"),
                  height: 12.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 12.h,
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) => const SizedBox.shrink(),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(4.w, 3.w, 4.w, 3.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${widget.poojadetail.packages![index].title}',
                    style: TextStyle(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w500,
                      color:
                          isDark ? primarylightColor : Get.theme.primaryColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  SizedBox(height: 1.w),
                  Text(
                    'Package for ${widget.poojadetail.packages![index].person} Person',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                      color: isDark ? Colors.white70 : Colors.black,
                    ),
                  ),
                  SizedBox(height: 1.w),
                  _buildPackagedetailswidget(index),
                  Align(
                    alignment: Alignment.topRight,
                    child: InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              backgroundColor:
                                  isDark ? darkCardColor : Colors.white,
                              iconPadding: EdgeInsets.only(right: 8),
                              icon: Align(
                                alignment: Alignment.topRight,
                                child: IconButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  icon: Icon(
                                    Icons.close,
                                    color:
                                        isDark ? Colors.white70 : Colors.black,
                                  ),
                                ),
                              ),
                              contentPadding: EdgeInsets.all(8),
                              title: Align(
                                alignment: Alignment.topLeft,
                                child: Text(
                                  '${widget.poojadetail.packages![index].title}',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w500,
                                    color: isDark
                                        ? primarylightColor
                                        : Get.theme.primaryColor,
                                  ),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                              content: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(
                                  widget.poojadetail.packages![index]
                                      .description!.length,
                                  (descriptionIndex) {
                                    return Column(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(2.w),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              FaIcon(
                                                FontAwesomeIcons.handPointRight,
                                                size: 18.sp,
                                                color: isDark
                                                    ? primarylightColor
                                                    : Get.theme.primaryColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              Flexible(
                                                child: Text(
                                                  '${widget.poojadetail.packages![index].description![descriptionIndex]}',
                                                  style: TextStyle(
                                                    fontSize: 16.sp,
                                                    fontWeight: FontWeight.w400,
                                                    color: isDark
                                                        ? Colors.white70
                                                        : Colors.black,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 1.w),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        );
                      },
                      child: Text(
                        'Read More',
                        style: TextStyle(
                          color: isDark
                              ? Colors.amberAccent
                              : Colors.blue.shade300,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ).tr(),
                    ),
                  ),
                  SizedBox(height: 2.w),
                  Text(
                    '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${widget.poojadetail.packages![index].packagePrice}',
                    style: TextStyle(
                      fontSize: 18.sp,
                      color:
                          isDark ? primarylightColor : Get.theme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  SizedBox(height: 3.w),
                  index == _currentIndex
                      ? _buildbooknowwidget(index)
                      : SizedBox(height: 1.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
