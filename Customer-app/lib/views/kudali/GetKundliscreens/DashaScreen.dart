import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../controllers/kundliController.dart';
import '../../../model/dashdetailmodel.dart';
import 'arrowbox.dart';
import 'kundlichartscreen.dart';

class DashaScreen extends StatefulWidget {
  final int? userid;
  const DashaScreen({super.key, required this.userid});

  @override
  State<DashaScreen> createState() => _DashaScreenState();
}

class _DashaScreenState extends State<DashaScreen> {
  final kundlicontroller = Get.find<KundliController>();

  @override
  void initState() {
    super.initState();
    loadDatafromApi();
  }

  loadDatafromApi() async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!kundlicontroller.addedItemsTable.contains('mahadasha >')) {
        kundlicontroller.addedItemsTable.add('mahadasha >');
        kundlicontroller.update();
      }
    });
    await kundlicontroller.getDasha(widget.userid);
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GetBuilder<KundliController>(
      builder: (kundlicontroller) => Scaffold(
        body: SingleChildScrollView(
            child: kundlicontroller.dashaDeatilmodel == null ||
                    kundlicontroller.dashaDeatilmodel == ""
                ? Container(
                    height: MediaQuery.of(context).size.height,
                    width: 100.w,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                : Column(
                    children: [
                      SizedBox(height: 4.h),
                      _buildtwobuttonswidget(kundlicontroller, isDark),
                      kundlicontroller.selecteddashaoption == 'vimshottari'
                          ? GetBuilder<KundliController>(
                              builder: (kundlicontroller) => Column(
                                children: [
                                  SizedBox(height: 4.h),
                                  if (kundlicontroller
                                      .addedItemsTable.isNotEmpty)
                                    Container(
                                      height: 4.h,
                                      margin:
                                          EdgeInsets.symmetric(horizontal: 5.w),
                                      child: ListView.separated(
                                        separatorBuilder: (context, index) =>
                                            SizedBox(width: 1.w),
                                        scrollDirection: Axis.horizontal,
                                        itemCount: kundlicontroller
                                            .addedItemsTable.length,
                                        itemBuilder: (context, index) {
                                          return GestureDetector(
                                              onTap: () {
                                                _removehandleHorizontalItemClick(
                                                    index);
                                              },
                                              child: ArrowBoxWidget(
                                                  datatitle: kundlicontroller
                                                      .addedItemsTable,
                                                  index: index));
                                        },
                                      ),
                                    ),
                                  Divider(),
                                  Container(
                                    margin:
                                        EdgeInsets.symmetric(horizontal: 5.w),
                                    height: 45.h,
                                    child: kundlicontroller.tableindex == 0
                                        ? customMahadashTab(
                                            kundlicontroller.dashaDeatilmodel
                                                ?.mahaDasha?.response!,
                                            isDark)
                                        : kundlicontroller.tableindex == 1
                                            ? customAntardashTab(
                                                kundlicontroller
                                                    .dashaDeatilmodel
                                                    ?.antarDasha
                                                    ?.response,
                                                isDark)
                                            : kundlicontroller.tableindex == 2
                                                ? custompratyantarashTab(
                                                    kundlicontroller
                                                        .dashaDeatilmodel
                                                        ?.paryantarDasha
                                                        ?.response,
                                                    isDark)
                                                : SizedBox(),
                                  ),
                                  _buildTopheading(
                                      tr('Understanding Your dasha')),
                                  SizedBox(height: 2.h),
                                  _buildtitlewidget(
                                      tr('Mahadasha Predictions'), isDark),
                                  SizedBox(height: 2.h),
                                  _builddashdatawidget(
                                      kundlicontroller, context, isDark),
                                ],
                              ),
                            )
                          : Column(
                              children: [
                                SizedBox(height: 2.h),
                                if (kundlicontroller
                                    .yaginiaddedItemsTable.isNotEmpty)
                                  SizedBox(height: 2.h),
                                Container(
                                  height: 4.h,
                                  margin: EdgeInsets.symmetric(horizontal: 5.w),
                                  child: ListView.separated(
                                    separatorBuilder: (context, index) =>
                                        SizedBox(width: 1.w),
                                    scrollDirection: Axis.horizontal,
                                    itemCount: kundlicontroller
                                        .yaginiaddedItemsTable.length,
                                    itemBuilder: (context, index) {
                                      return GestureDetector(
                                          onTap: () {
                                            _removehandleHorizontalItemClickyogini(
                                                index);
                                          },
                                          child: ArrowBoxWidget(
                                              datatitle: kundlicontroller
                                                  .yaginiaddedItemsTable,
                                              index: index));
                                    },
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                SizedBox(
                                  height: 50.h,
                                  width: 90.w,
                                  child: kundlicontroller.yagnitableindex == 0
                                      ? yoginidashTab(
                                          kundlicontroller.dashaDeatilmodel
                                              ?.yoginiDashaMain?.response,
                                          isDark)
                                      : yagnisubdashTab(
                                          kundlicontroller
                                              .dashaDeatilmodel?.yoginiDashaSub,
                                          isDark),
                                ),
                              ],
                            ),
                    ],
                  )),
      ),
    );
  }

  Container _buildtwobuttonswidget(
      KundliController kundlicontroller, bool isDark) {
    return Container(
      height: 7.h,
      width: 100.w,
      margin: EdgeInsets.symmetric(horizontal: 5.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  kundlicontroller.selecteddashaoption = 'vimshottari';

                  kundlicontroller.update();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(2.w),
                        topLeft: Radius.circular(2.w)),
                    color: kundlicontroller.selecteddashaoption == 'vimshottari'
                        ? isDark
                            ? primarylightColor
                            : Get.theme.primaryColor
                        : Colors.grey,
                  ),
                  child: Center(
                    child: Text(
                      'vimshottari',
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
                  kundlicontroller.selecteddashaoption = 'Yogini';
                  kundlicontroller.update();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(2.w),
                        topRight: Radius.circular(2.w)),
                    color: kundlicontroller.selecteddashaoption == 'Yogini'
                        ? isDark
                            ? primarylightColor
                            : Get.theme.primaryColor
                        : Colors.grey,
                  ),
                  child: Center(
                    child: Text(
                      'Yogini',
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
    );
  }

  void _removehandleHorizontalItemClick(int index) {
    log('remove index is ${index}');
    if (kundlicontroller.tableindex <= 0) {
      return;
    }
    kundlicontroller.addedItemsTable =
        kundlicontroller.addedItemsTable.sublist(0, index + 1);
    kundlicontroller.tableindex = index;
    kundlicontroller.update();
  }

  void _removehandleHorizontalItemClickyogini(int index) {
    log('remove index is ${index}');
    if (kundlicontroller.yagnitableindex <= 0) {
      return;
    }
    kundlicontroller.yaginiaddedItemsTable =
        kundlicontroller.yaginiaddedItemsTable.sublist(0, index + 1);
    kundlicontroller.yagnitableindex = index;
    kundlicontroller.update();
  }

  yoginidashTab(YoginiDashaMainResponse? dashalist, bool isDark) {
    return Column(
      children: [
        Container(
          height: 6.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(3.w)),
            border: Border.all(
                color: isDark ? Colors.white : Colors.black, width: 0.5),
          ),
          child: Row(
            children: [
              buildTableHeaderCellSmall("Planet"),
              buildVerticalDivider(isDark),
              buildTableHeaderCellSmall("Start Date"),
              buildVerticalDivider(isDark),
              buildTableHeaderCellSmall("End-Date"),
              buildVerticalDivider(isDark),
              buildTableHeaderCellSmall("Dasha Lord"),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: kundlicontroller
                .dashaDeatilmodel?.yoginiDashaMain?.response?.dashaList?.length,
            itemBuilder: (context, index) {
              final startDate = index == 0
                  ? _shortDate(dashalist?.startDate?.toString())
                  : _shortDate(dashalist?.dashaEndDates?[index - 1]);
              return Column(
                children: [
                  InkWell(
                    onTap: () {
                      kundlicontroller.yagnidashaindextable = index;
                      kundlicontroller.yagnitableindex =
                          kundlicontroller.yagnidashaindextable + 1;
                      if (!kundlicontroller.yaginiaddedItemsTable
                          .contains('${dashalist?.dashaList?[index].name}')) {
                        kundlicontroller.yaginiaddedItemsTable
                            .add('${dashalist?.dashaList?[index].name} >');
                      }
                      kundlicontroller.update();
                    },
                    child: Row(
                      children: [
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            dashalist?.dashaList?[index].name ?? "", isDark),
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(startDate, isDark),
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            _shortDate(dashalist?.dashaEndDates?[index]),
                            isDark),
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            dashalist?.dashaLordList?[index] ?? "", isDark),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 18.sp,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        buildVerticalDivider(isDark),
                      ],
                    ),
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

  customMahadashTab(MahaDashaResponse? dashalist, bool isDark) {
    return Column(
      children: [
        Container(
          height: 6.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(3.w)),
            border: Border.all(
                color: isDark ? Colors.white : Colors.black, width: 0.5),
          ),
          child: Row(
            children: [
              buildTableHeaderCellSmall("Planet"),
              buildVerticalDivider(isDark),
              buildTableHeaderCellSmall("Start Date"),
              buildVerticalDivider(isDark),
              buildTableHeaderCellSmall("End-Date"),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: kundlicontroller.dashaDeatilmodel?.mahaDashaPrediction
                ?.response!.dashas!.length,
            itemBuilder: (context, index) {
              return Column(
                children: [
                  InkWell(
                    onTap: () {
                      kundlicontroller.dashaindextable = index;
                      kundlicontroller.tableindex =
                          kundlicontroller.tableindex + 1;
                      if (!kundlicontroller.addedItemsTable
                          .contains('AntarDasha >')) {
                        kundlicontroller.addedItemsTable.add('AntarDasha >');
                      }
                      kundlicontroller.update();

                      log('colum clicked is ${kundlicontroller.dashaindextable} and inner index is ${kundlicontroller.tableindex}');
                    },
                    child: Row(
                      children: [
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            dashalist?.mahadasha?[index] ?? "", isDark),
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            _shortDate(
                                dashalist?.mahadashaStartDates?[index]),
                            isDark),
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            (dashalist?.mahadashaStartDates != null &&
                                    index + 1 <
                                        dashalist!.mahadashaStartDates!.length)
                                ? _shortDate(
                                    dashalist.mahadashaStartDates![index + 1])
                                : "",
                            isDark),
                        buildVerticalDivider(isDark),
                      ],
                    ),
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

//1
  yagnisubdashTab(YoginiDashaSub? chardasha, bool isDark) {
    return GetBuilder<KundliController>(
      builder: (kundlicontroller) => Column(
        children: [
          Container(
            height: 6.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(3.w)),
              border: Border.all(
                  color: isDark ? Colors.white : Colors.black, width: 0.5),
            ),
            child: Row(
              children: [
                buildTableHeaderCellSmall("Planet"),
                buildVerticalDivider(isDark),
                buildTableHeaderCellSmall("Start Date"),
                buildVerticalDivider(isDark),
                buildTableHeaderCellSmall("End-Date"),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: chardasha
                      ?.response?[kundlicontroller.yagnidashaindextable]
                      .subDashaList?.length ??
                  0,
              itemBuilder: (context, index) {
                log('chardasha subdashalist ${chardasha!.response?[kundlicontroller.yagnidashaindextable].subDashaList![index].name}');
                log('chardasha subdashalist 2 ${chardasha.response?[kundlicontroller.yagnidashaindextable].subDashaList?.length}');
                final subDasha =
                    chardasha.response![kundlicontroller.yagnidashaindextable];
                final startDate = index == 0
                    ? _shortDate(subDasha.subDashaStartDates)
                    : _shortDate(subDasha.subDashaEndDates?[index - 1]);
                return Column(
                  children: [
                    Row(
                      children: [
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            subDasha.subDashaList![index].name,
                            isDark),
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(startDate, isDark),
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            _shortDate(
                                subDasha.subDashaEndDates![index].toString()),
                            isDark),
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
      ),
    );
  }

//1
  customAntardashTab(AntarDashaResponse? dashalist, bool isDark) {
    return GetBuilder<KundliController>(
      builder: (kundlicontroller) => Column(
        children: [
          Container(
            height: 6.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(3.w)),
              border: Border.all(
                  color: isDark ? Colors.white : Colors.black, width: 0.5),
            ),
            child: Row(
              children: [
                buildTableHeaderCellSmall("Antardasha"),
                buildVerticalDivider(isDark),
                buildTableHeaderCellSmall("Start Date"),
                buildVerticalDivider(isDark),
                buildTableHeaderCellSmall("End-Date"),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: dashalist?.antardashas?.length ?? 0,
              itemBuilder: (context, index) {
                return Column(
                  children: [
                    InkWell(
                      onTap: () {
                        kundlicontroller.antardashaindextable = index;
                        kundlicontroller.tableindex =
                            kundlicontroller.tableindex + 1;
                        if (!kundlicontroller.addedItemsTable
                            .contains('pratyantarDasha >')) {
                          kundlicontroller.addedItemsTable
                              .add('pratyantarDasha >');
                        }
                        kundlicontroller.update();

                        log('colum clicked is ${kundlicontroller.dashaindextable} and inner index is ${kundlicontroller.tableindex}');
                      },
                      child: Row(
                        children: [
                          buildVerticalDivider(isDark),
                          buildTableCellSmall(
                              dashalist!.antardashas![
                                  kundlicontroller.dashaindextable][index],
                              isDark),
                          buildVerticalDivider(isDark),
                          buildTableCellSmall(
                              _antardashaStartDate(
                                  kundlicontroller, kundlicontroller.dashaindextable, index),
                              isDark),
                          buildVerticalDivider(isDark),
                          buildTableCellSmall(
                              dashalist.antardashaOrder![
                                  kundlicontroller.dashaindextable][index],
                              isDark),
                          buildVerticalDivider(isDark),
                        ],
                      ),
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
      ),
    );
  }

  // Backend gives antardasha end dates only; the start of each antardasha is
  // the previous antardasha's end, and the first antardasha of a mahadasha
  // starts where that mahadasha truly starts (unclipped by birth date for the
  // mahadasha running at birth).
  String _antardashaStartDate(
      KundliController kundlicontroller, int mahaIndex, int antarIndex) {
    final mahaResponse = kundlicontroller.dashaDeatilmodel?.mahaDasha?.response;
    final antarOrder =
        kundlicontroller.dashaDeatilmodel?.antarDasha?.response?.antardashaOrder;
    if (antarIndex > 0) {
      return antarOrder?[mahaIndex][antarIndex - 1] ?? "";
    }
    if (mahaIndex == 0) {
      return mahaResponse?.dashaStartDate ?? "";
    }
    return mahaResponse?.mahadashaStartDates?[mahaIndex] ?? "";
  }

//3 tab in table
  custompratyantarashTab(ParyantarDashaResponse? prayantarlist, bool isDark) {
    return GetBuilder<KundliController>(
      builder: (kundlicontroller) => Column(
        children: [
          Container(
            height: 6.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(3.w)),
              border: Border.all(
                  color: isDark ? Colors.white : Colors.black, width: 0.5),
            ),
            child: Row(
              children: [
                buildTableHeaderCellSmall("Prayantar"),
                buildVerticalDivider(isDark),
                buildTableHeaderCellSmall("Start Date"),
                buildVerticalDivider(isDark),
                buildTableHeaderCellSmall("End-Date"),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: prayantarlist
                      ?.paryantardasha?[kundlicontroller.dashaindextable]
                      [kundlicontroller.antardashaindextable]
                      .length ??
                  0,
              itemBuilder: (context, index) {
                return Column(
                  children: [
                    Row(
                      children: [
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            prayantarlist
                                ?.paryantardasha?[kundlicontroller.dashaindextable]
                                    [kundlicontroller.antardashaindextable]
                                [index],
                            isDark),
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            _paryantarStartDate(
                                kundlicontroller, index),
                            isDark),
                        buildVerticalDivider(isDark),
                        buildTableCellSmall(
                            prayantarlist
                                ?.paryantardashaOrder?[kundlicontroller.dashaindextable]
                                    [kundlicontroller.antardashaindextable]
                                [index],
                            isDark),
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
      ),
    );
  }

  // Same logic as antardasha start dates, one level deeper: the first
  // paryantardasha of an antardasha starts where that antardasha starts.
  String _paryantarStartDate(KundliController kundlicontroller, int index) {
    final paryantarOrder = kundlicontroller
        .dashaDeatilmodel?.paryantarDasha?.response?.paryantardashaOrder;
    final mahaIndex = kundlicontroller.dashaindextable;
    final antarIndex = kundlicontroller.antardashaindextable;
    if (index > 0) {
      return paryantarOrder?[mahaIndex][antarIndex][index - 1] ?? "";
    }
    return _antardashaStartDate(kundlicontroller, mahaIndex, antarIndex);
  }
}

// Drops the weekday-time-GMT portion some API date strings carry
// (e.g. "Wed Apr 10 1996 00:00:00 GMT+0000 ...") down to "Wed Apr 10 1996",
// matching the short form the Mahadasha endpoints already use.
String _shortDate(String? date) {
  if (date == null || date.isEmpty) return "";
  final parts = date.split(' ');
  return parts.length > 4 ? parts.take(4).join(' ') : date;
}

Widget buildTableHeaderCellSmall(String text) {
  return Expanded(
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      alignment: Alignment.center,
      child: Text(
        text.toUpperCase(),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13.sp,
        ),
      ),
    ),
  );
}

Widget buildTableCellSmall(String? text, bool isDark) {
  return Expanded(
    child: Container(
      constraints: BoxConstraints(minHeight: 6.h),
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      alignment: Alignment.center,
      child: Text(
        text ?? "",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
          color: isDark ? Colors.white : Colors.black,
        ),
      ),
    ),
  );
}

Container _buildtitlewidget(String title, bool isDark) {
  return Container(
    alignment: Alignment.centerLeft,
    margin: EdgeInsets.symmetric(horizontal: 5.w),
    child: Text(
      title,
      style: Get.theme.primaryTextTheme.titleMedium!.copyWith(
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : Colors.black,
        fontSize: 16.sp,
      ),
    ).tr(),
  );
}

Container _buildTopheading(String title) {
  return Container(
    alignment: Alignment.centerLeft,
    margin: EdgeInsets.symmetric(horizontal: 5.w),
    child: Text(
      title,
      style: Get.theme.primaryTextTheme.titleMedium!.copyWith(
        fontWeight: FontWeight.w300,
        color: Colors.black87,
        fontSize: 16.sp,
      ),
    ).tr(),
  );
}

_builddashdatawidget(kundlicontroller, context, bool isDark) {
  return Column(
    children: List.generate(
        kundlicontroller.dashaDeatilmodel?.mahaDashaPrediction?.response!
                .dashas!.length ??
            0, (index) {
      return Column(
        children: [
          SizedBox(height: 2.h),
          Container(
            width: 100.w,
            height: 5.h,
            margin: EdgeInsets.symmetric(horizontal: 5.w),
            decoration: BoxDecoration(
              color: isDark ? darkCardColor : Colors.white,
            ),
            child: Row(
              children: [
                Text(
                  '${kundlicontroller.dashaDeatilmodel?.mahaDashaPrediction?.response!.dashas?[index].dasha}',
                  style: Get.theme.textTheme.bodySmall!.copyWith(
                      color: isDark ? Colors.white : Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp),
                ),
                Text(
                  '(${kundlicontroller.dashaDeatilmodel?.mahaDashaPrediction?.response!.dashas?[index].dashaStartYear}',
                  style: Get.theme.textTheme.bodySmall!.copyWith(
                      color: isDark ? Colors.white : Colors.black,
                      fontWeight: FontWeight.w400,
                      fontSize: 16.sp),
                ),
                Text(
                  '-${kundlicontroller.dashaDeatilmodel?.mahaDashaPrediction?.response!.dashas?[index].dashaEndYear})',
                  style: Get.theme.textTheme.bodySmall!.copyWith(
                      color: isDark ? Colors.white : Colors.black,
                      fontWeight: FontWeight.w400,
                      fontSize: 16.sp),
                )
              ],
            ),
          ),
          SizedBox(height: 2.h),
          Container(
            width: 100.w,
            padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.w),
            decoration: BoxDecoration(
              color: isDark ? darkCardColor : Colors.white,
              borderRadius: BorderRadius.circular(3.w),
              border: Border.all(
                  color: isDark ? darkBorderColor : Colors.grey, width: 0.5),
            ),
            margin: EdgeInsets.symmetric(horizontal: 5.w),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                      text: tr('Prediction : '),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 18.sp)),
                  TextSpan(
                      text:
                          '${kundlicontroller.dashaDeatilmodel?.mahaDashaPrediction?.response!.dashas?[index].prediction}',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: isDark ? Colors.white : Colors.black,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                          )),
                ],
              ),
            ),
          ),
          SizedBox(height: 2.h),
          Container(
            width: 100.w,
            margin: EdgeInsets.symmetric(horizontal: 5.w),
            padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.w),
            decoration: BoxDecoration(
              color: isDark ? darkCardColor : Colors.white,
              borderRadius: BorderRadius.circular(3.w),
              border: Border.all(
                  color: isDark ? darkBorderColor : Colors.grey, width: 0.5),
            ),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: tr('Planet in Zodiac : '),
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                        fontSize: 18.sp),
                  ),
                  TextSpan(
                    text:
                        '${kundlicontroller.dashaDeatilmodel?.mahaDashaPrediction?.response!.dashas?[index].planetInZodiac}',
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                        ),
                  ),
                ],
              ),
            ),
          )
        ],
      );
    }),
  );
}
