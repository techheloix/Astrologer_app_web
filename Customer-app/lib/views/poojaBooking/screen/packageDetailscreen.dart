// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/views/poojaBooking/model/poojalistmodel.dart';
import 'package:astrodev_guru_customer/views/poojaBooking/screen/addpoojadeveryaddress.dart';
import 'package:astrodev_guru_customer/widget/horoscopeRotateWidget.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class Packagedetailscreen extends StatefulWidget {
  final PoojaList poojadetail;
  const Packagedetailscreen({
    super.key,
    required this.poojadetail,
  });

  @override
  State<Packagedetailscreen> createState() => _PackagedetailscreenState();
}

class _PackagedetailscreenState extends State<Packagedetailscreen> {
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
                  height: 46.h,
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
                      activeDotColor: Get.theme.primaryColor,
                      dotColor: const Color(0xFF969DFF),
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
            () => AddPoojaDeliveryAddress(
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
                    ? Colors.orange.shade900.withOpacity(0.4)
                    : Colors.orange.shade100),
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: isDark
                  ? [
                      const Color(0xFF2D1F18),
                      darkCardColor,
                    ]
                  : [
                      const Color(0xFFFFE4C9),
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
                  height: index == _currentIndex ? 11.h : 9.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 9.h,
                    color: isDark ? darkCardColor : Colors.grey.shade200,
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
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => PoojaDialog(
                            title:
                                widget.poojadetail.packages![index].title ?? '',
                            descriptions: widget
                                    .poojadetail.packages![index].description ??
                                [],
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 1.w),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Read More',
                              style: TextStyle(
                                color: isDark
                                    ? Colors.amberAccent
                                    : const Color.fromARGB(255, 8, 0, 255),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ).tr(),
                            SizedBox(width: 4),
                            Icon(
                              Icons.arrow_downward_outlined,
                              color: isDark
                                  ? Colors.amberAccent
                                  : const Color.fromARGB(255, 255, 17, 0),
                              size: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 2.w),
                  global.getSystemFlagValueForLogin(
                              global.systemFlagNameList.walletType) ==
                          "Wallet"
                      ? Text(
                          '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${widget.poojadetail.packages![index].packagePrice}',
                          style: TextStyle(
                            fontSize: 18.sp,
                            color: isDark
                                ? primarylightColor
                                : Get.theme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.poojadetail.packages![index].packagePrice.toString().split(".").first}',
                              style: TextStyle(
                                fontSize: 18.sp,
                                color: isDark
                                    ? primarylightColor
                                    : Get.theme.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            SizedBox(
                              width: 1.w,
                            ),
                            Image.network(
                              global.getSystemFlagValueForLogin(
                                  global.systemFlagNameList.coinIcon),
                              height: 2.2.h,
                              errorBuilder: (context, error, stackTrace) =>
                                  Image.asset(
                                'assets/images/coin.png',
                                height: 2.2.h,
                              ),
                            ),
                          ],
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

class PoojaDialog extends StatelessWidget {
  final String title;
  final List<dynamic> descriptions;

  const PoojaDialog({
    Key? key,
    required this.title,
    required this.descriptions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          color: Colors.transparent,
          child: GestureDetector(
            child: DraggableScrollableSheet(
              initialChildSize: 0.6,
              minChildSize: 0.5,
              maxChildSize: 0.85,
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: isDark ? darkCardColor : Colors.white,
                    borderRadius: BorderRadius.circular(0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Container(
                    color: (isDark ? primarylightColor : Get.theme.primaryColor)
                        .withOpacity(0.1),
                    child: Stack(
                      children: [
                        Positioned(
                            top: -80,
                            right: -90,
                            child: const HoroscopeRotateAnimation(size: 250)),
                        Column(
                          children: [
                            // Drag Handle
                            Container(
                              margin: EdgeInsets.only(top: 12),
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.grey.shade700
                                    : Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            SizedBox(height: 15),
                            // Header Section
                            Container(
                              padding: EdgeInsets.fromLTRB(20, 16, 12, 16),
                              child: Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          isDark
                                              ? primarylightColor
                                              : Get.theme.primaryColor,
                                          (isDark
                                                  ? primarylightColor
                                                  : Get.theme.primaryColor)
                                              .withOpacity(0.7),
                                        ],
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.auto_awesome_rounded,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      title,
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? primarylightColor
                                            : Get.theme.primaryColor,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.grey.shade900
                                          : Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: IconButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      icon: Icon(
                                        Icons.close_rounded,
                                        color: isDark
                                            ? Colors.grey.shade300
                                            : Colors.grey.shade700,
                                      ),
                                      splashRadius: 24,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Content Section
                            Expanded(
                              child: ListView.builder(
                                controller: scrollController,
                                padding: EdgeInsets.all(20),
                                itemCount: descriptions.length,
                                itemBuilder: (context, index) {
                                  return Container(
                                    margin: EdgeInsets.only(bottom: 16),
                                    padding: EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color:
                                          isDark ? darkCardColor : Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: (isDark
                                                ? primarylightColor
                                                : Get.theme.primaryColor)
                                            .withOpacity(0.15),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.03),
                                          blurRadius: 10,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          margin: EdgeInsets.only(top: 2),
                                          padding: EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                (isDark
                                                        ? primarylightColor
                                                        : Get
                                                            .theme.primaryColor)
                                                    .withOpacity(0.2),
                                                (isDark
                                                        ? primarylightColor
                                                        : Get
                                                            .theme.primaryColor)
                                                    .withOpacity(0.1),
                                              ],
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: FaIcon(
                                            FontAwesomeIcons.circleCheck,
                                            size: 16,
                                            color: isDark
                                                ? primarylightColor
                                                : Get.theme.primaryColor,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            '${descriptions[index]}',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color: isDark
                                                  ? Colors.white70
                                                  : Colors.grey.shade800,
                                              height: 1.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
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
    );
  }
}
