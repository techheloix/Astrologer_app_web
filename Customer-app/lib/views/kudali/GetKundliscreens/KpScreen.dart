// ignore_for_file: deprecated_member_use

import 'dart:developer';

import 'package:astrodev_guru_customer/views/kudali/FullSizeSvgPainter.dart';
import 'package:astrodev_guru_customer/views/kudali/GetKundliscreens/kundlichartscreen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../controllers/kundliController.dart';
import '../../../model/basicDetailmodel.dart';

class KpScreen extends StatefulWidget {
  final int? userid;
  final PlanetDetails? planetDetails;

  const KpScreen({
    super.key,
    required this.userid,
    required this.planetDetails,
  });

  @override
  State<KpScreen> createState() => _KpScreenState();
}

class _KpScreenState extends State<KpScreen> {
  final kundlicontroller = Get.find<KundliController>();
  TapDownDetails? _doubleTapDetails;
  final _transformationController = TransformationController();
  @override
  void initState() {
    super.initState();
    log('kp user id is->  ${widget.userid}');
    log('kp key->  kp_chalit');
    _fetchDataForKpTab("kp_chalit");
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 3.h),
            GetBuilder<KundliController>(
              builder: (kundlicontroller) => SizedBox(
                height: 8.h,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            kundlicontroller.selectedDirection = 'north';
                            kundlicontroller.svgImageKp = null;

                            kundlicontroller.update();

                            _fetchDataForKpTab(
                              "kp_chalit",
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 3.w, vertical: 3.w),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(2.w),
                                  topLeft: Radius.circular(2.w)),
                              color:
                                  kundlicontroller.selectedDirection == 'north'
                                      ? isDark
                                          ? primarylightColor
                                          : Get.theme.primaryColor
                                      : Colors.grey,
                            ),
                            child: Center(
                              child: Text(
                                'North',
                                style: TextStyle(
                                  color: isDark ? darkCardColor : Colors.white,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14.sp,
                                ),
                              ).tr(),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            kundlicontroller.selectedDirection = 'south';
                            kundlicontroller.svgImageKp = null;
                            kundlicontroller.update();
                            _fetchDataForKpTab('kp_chalit');
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 3.w, vertical: 3.w),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                  bottomRight: Radius.circular(2.w),
                                  topRight: Radius.circular(2.w)),
                              color:
                                  kundlicontroller.selectedDirection == 'south'
                                      ? isDark
                                          ? primarylightColor
                                          : Get.theme.primaryColor
                                      : Colors.grey,
                            ),
                            child: Center(
                              child: Text(
                                'South',
                                style: TextStyle(
                                  color: isDark ? darkCardColor : Colors.white,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14.sp,
                                ),
                              ).tr(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 1.h),
            GetBuilder<KundliController>(
              builder: (kundlicontroller) => Stack(
                clipBehavior: Clip.none,
                children: [
                  GestureDetector(
                    onDoubleTapDown: (d) => _doubleTapDetails = d,
                    onDoubleTap: _handleDoubleTap,
                    child: InteractiveViewer(
                      transformationController: _transformationController,
                      boundaryMargin: EdgeInsets.all(10.0),
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Center(
                        child: Container(
                          width: 90.w,
                          height: 90.w,
                          color: Colors.white,
                          child: kundlicontroller.isDataLoaded
                              ? (kundlicontroller.svgImageKp != null
                                  ? CustomPaint(
                                      painter: FullSizeSvgPainter(
                                          kundlicontroller.svgImageKp),
                                    )
                                  : Center(child: CircularProgressIndicator()))
                              : Center(child: CircularProgressIndicator()),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: InkWell(
                        onTapDown: (d) => _doubleTapDetails = d,
                        onTap: _handleDoubleTap,
                        child: CircleAvatar(
                          radius: 3.h,
                          backgroundColor: Colors.black26,
                          child: Icon(
                            Icons.zoom_in,
                            size: 22.sp,
                          ),
                        )),
                  )
                ],
              ),
            ),
            SizedBox(height: 2.h),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 5.w),
              alignment: Alignment.centerLeft,
              child: Text('Planet',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  )).tr(),
            ),
            Column(
              children: [
                GetBuilder<KundliController>(
                  builder: (kundlicontroller) => Container(
                    margin: EdgeInsets.symmetric(horizontal: 5.w),
                    height: 10.h,
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            //signin
                            kundlicontroller.isNakshatraTapped = false;
                            kundlicontroller.update();
                          },
                          child: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(2.w),
                                ),
                                border: kundlicontroller.isNakshatraTapped ==
                                        false
                                    ? Border.all(color: Colors.pink, width: 1)
                                    : Border.all(
                                        color: Colors.grey, width: 0.5),
                                color:
                                    kundlicontroller.isNakshatraTapped == false
                                        ? Colors.pink.shade50
                                        : Colors.grey.shade50),
                            child: Text(
                              'Sign',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w400,
                                    color: kundlicontroller.isNakshatraTapped ==
                                            false
                                        ? Colors.pink
                                        : Colors.grey.shade500,
                                  ),
                            ).tr(),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        GestureDetector(
                          onTap: () {
                            //Nakshatra
                            kundlicontroller.isNakshatraTapped = true;
                            kundlicontroller.update();
                          },
                          child: Container(
                            padding: EdgeInsets.all(2.w),
                            child: Text(
                              'Nakshatra',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w400,
                                    color: kundlicontroller.isNakshatraTapped ==
                                            true
                                        ? Colors.pink
                                        : Colors.grey.shade500,
                                  ),
                            ).tr(),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(2.w),
                                ),
                                border: kundlicontroller.isNakshatraTapped
                                    ? Border.all(color: Colors.pink, width: 1)
                                    : Border.all(
                                        color: Colors.grey, width: 0.5),
                                color: kundlicontroller.isNakshatraTapped
                                    ? Colors.pink.shade50
                                    : Colors.grey.shade50),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GetBuilder<KundliController>(
                  builder: (kundlicontroller) => Container(
                    padding: EdgeInsets.all(4.w),
                    height: 60.h,
                    child: kundlicontroller.isNakshatraTapped == false
                        ? customSignInTableWidget(widget.planetDetails, isDark)
                        : customNakshatraInTableWidget(
                            widget.planetDetails, isDark),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  customNakshatraInTableWidget(PlanetDetails? planetDetails, bool isDark) {
    var astrolist = widget.planetDetails?.response;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(3.w)),
            border: Border.all(
                color: isDark ? Colors.white : Colors.black, width: 0.5),
          ),
          child: Row(
            children: [
              buildTableHeaderCell("Planet"),
              buildVerticalDivider(isDark),
              buildTableHeaderCell("Nakshatra"),
              buildVerticalDivider(isDark),
              buildTableHeaderCell("Naksh lord"),
              buildVerticalDivider(isDark),
              buildTableHeaderCell("House"),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: 10,
            itemBuilder: (context, index) {
              Map<int, The0?> astroMap = {
                0: astrolist?.the0,
                1: astrolist?.the1,
                2: astrolist?.the2,
                3: astrolist?.the3,
                4: astrolist?.the4,
                5: astrolist?.the5,
                6: astrolist?.the6,
                7: astrolist?.the7,
                8: astrolist?.the8,
                9: astrolist?.the9,
              };
              return Column(
                children: [
                  Row(
                    children: [
                      buildVerticalDivider(isDark),
                      buildTableCell(astroMap[index]!.fullName ?? "", isDark),
                      buildVerticalDivider(isDark),
                      buildTableCell(astroMap[index]!.nakshatra ?? "", isDark),
                      buildVerticalDivider(isDark),
                      buildTableCell(
                          astroMap[index]!.nakshatraLord ?? "", isDark),
                      buildVerticalDivider(isDark),
                      buildTableCell(
                          astroMap[index]?.house.toString() ?? "", isDark),
                      buildVerticalDivider(isDark),
                    ],
                  ),
                  Container(
                    height: 0.4,
                    width: 100.w,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  customSignInTableWidget(PlanetDetails? planetDetails, bool isDark) {
    var astrolist = widget.planetDetails?.response;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(3.w)),
            border: Border.all(
                color: isDark ? Colors.white : Colors.black, width: 0.5),
          ),
          child: Row(
            children: [
              buildTableHeaderCell("Planet"),
              buildVerticalDivider(isDark),
              buildTableHeaderCell("Sign"),
              buildVerticalDivider(isDark),
              buildTableHeaderCell("Signlord"),
              buildVerticalDivider(isDark),
              buildTableHeaderCell("Degree"),
              buildVerticalDivider(isDark),
              buildTableHeaderCell("House"),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: 10,
            itemBuilder: (context, index) {
              Map<int, The0?> astroMap = {
                0: astrolist?.the0,
                1: astrolist?.the1,
                2: astrolist?.the2,
                3: astrolist?.the3,
                4: astrolist?.the4,
                5: astrolist?.the5,
                6: astrolist?.the6,
                7: astrolist?.the7,
                8: astrolist?.the8,
                9: astrolist?.the9,
              };

              return Column(
                children: [
                  Row(
                    children: [
                      buildVerticalDivider(isDark),
                      buildTableCell(astroMap[index]!.fullName ?? "", isDark),
                      buildVerticalDivider(isDark),
                      buildTableCell(astroMap[index]!.zodiac ?? "", isDark),
                      buildVerticalDivider(isDark),
                      buildTableCell(astroMap[index]!.zodiacLord ?? "", isDark),
                      buildVerticalDivider(isDark),
                      buildTableCell(
                          astroMap[index]?.localDegree!.toStringAsFixed(2) ??
                              "",
                          isDark),
                      buildVerticalDivider(isDark),
                      buildTableCell(
                          astroMap[index]?.house.toString() ?? "", isDark),
                      buildVerticalDivider(isDark),
                    ],
                  ),
                  Container(
                    height: 0.4,
                    width: 100.w,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
    } else {
      final position = _doubleTapDetails?.localPosition;
      _transformationController.value = Matrix4.identity()
        ..translate(-position!.dx, -position.dy)
        ..scale(1.5);
    }
  }

  void _fetchDataForKpTab(String tabKey) async {
    if (widget.userid == null) return;

    print('Fetching  with userId ${widget.userid}');
    await kundlicontroller.getChartDetails(
      widget.userid!,
      tabKey,
      kundlicontroller.selectedDirection,
    );
    await createSvgImage(kundlicontroller.chartDeatilmodel?.chartDetails ?? '');
  }

  Future createSvgImage(String svg) async {
    if (svg.isEmpty) return;

    try {
      final pictureInfo = await vg.loadPicture(SvgStringLoader(svg), null);
      final img = await pictureInfo.picture.toImage(500, 500);

      kundlicontroller.svgImageKp = img;
      pictureInfo.picture.dispose();

      // Ensure the state update is handled correctly
      kundlicontroller.isDataLoaded = true;
      kundlicontroller.update();
    } catch (e) {
      print('Error creating SVG image: $e');
      kundlicontroller.isDataLoaded = false;
      kundlicontroller.update();
    }
  }
}
