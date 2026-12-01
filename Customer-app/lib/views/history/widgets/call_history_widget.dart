// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/controllers/IntakeController.dart';
import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/call/onetooneAudio/call_history_detail_screen.dart';
import 'package:astrodev_guru_customer/views/fakeskelton.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:skeletonizer/skeletonizer.dart';

class CallHistoryWidget extends StatefulWidget {
  final ScrollController scrollController;
  const CallHistoryWidget({Key? key, required this.scrollController})
      : super(key: key);

  @override
  State<CallHistoryWidget> createState() => _CallHistoryWidgetState();
}

class _CallHistoryWidgetState extends State<CallHistoryWidget> {
  int selectedIndex = 0; // 0 for Completed, 1 for Schedule

  Widget buildCountdown(DateTime scheduledDate, {String? scheduledTime}) {
    DateTime target = scheduledDate;

    // If you have a separate time string like "15:30"
    if (scheduledTime != null && scheduledTime.contains(":")) {
      final parts = scheduledTime.split(":");
      target = target.copyWith(
        hour: int.tryParse(parts[0]) ?? 0,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    }

    int endTime = target.millisecondsSinceEpoch;

    return CountdownTimer(
      endTime: endTime,
      widgetBuilder: (_, time) {
        if (time == null) {
          return Text(
            "Starting now",
            style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w600,
            ),
          );
        }
        return Text(
          "Starts in: "
          "${time.days != null ? "${time.days}d " : ""}"
          "${time.hours != null ? "${time.hours}h " : ""}"
          "${time.min != null ? "${time.min}m " : ""}"
          "${time.sec != null ? "${time.sec}s" : ""}",
          style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w500,
              fontSize: 16.sp),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: () async {
        final historyController = Get.find<HistoryController>();
        historyController.callHistoryList = [];
        historyController.callHistoryList.clear();
        historyController.callAllDataLoaded = false;
        historyController.update();
        await historyController.getCallHistory(global.currentUserId!, false);
      },
      child: SizedBox(
        height: 90.h,
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade900 : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedIndex = 0;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: selectedIndex == 0
                              ? (isDark
                                  ? primarylightColor.withOpacity(0.2)
                                  : Get.theme.primaryColor)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Completed',
                          style: TextStyle(
                            color: selectedIndex == 0
                                ? (isDark ? primarylightColor : Colors.white)
                                : (isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700),
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                          ),
                        ).tr(),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedIndex = 1;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: selectedIndex == 1
                              ? (isDark
                                  ? primarylightColor.withOpacity(0.2)
                                  : Get.theme.primaryColor)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Scheduled',
                          style: TextStyle(
                            color: selectedIndex == 1
                                ? (isDark ? primarylightColor : Colors.white)
                                : (isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700),
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                          ),
                        ).tr(),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Show content accordingly
            selectedIndex == 0
                ? GetBuilder<HistoryController>(
                    builder: (historyController) {
                      return historyController.callHistoryList.isNotEmpty
                          ? Expanded(
                              child: RefreshIndicator(
                                onRefresh: () async {
                                  historyController.callHistoryList = [];
                                  historyController.callHistoryList.clear();
                                  historyController.callAllDataLoaded = false;
                                  historyController.update();
                                  await historyController.getCallHistory(
                                      global.currentUserId!, false);
                                },
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  scrollDirection: Axis.vertical,
                                  controller: widget.scrollController,
                                  itemCount:
                                      historyController.callHistoryList.length,
                                  itemBuilder: (context, index) {
                                    return Skeletonizer(
                                      enabled: historyController.isloading,
                                      child: GestureDetector(
                                        onTap: () async {
                                          IntakeController intakeController =
                                              Get.find<IntakeController>();
                                          global.showOnlyLoaderDialog(context);

                                          await Future.wait<void>([
                                            intakeController
                                                .getFormIntakeData(),
                                            historyController
                                                .getCallHistoryById(
                                                    historyController
                                                        .callHistoryList[index]
                                                        .id!)
                                          ]);
                                          global.hideLoader();
                                          Get.to(() => CallHistoryDetailScreen(
                                                astrologerId: historyController
                                                    .callHistoryList[index]
                                                    .astrologerId!,
                                                astrologerProfile:
                                                    historyController
                                                            .callHistoryList[
                                                                index]
                                                            .profileImage ??
                                                        "",
                                                index: index,
                                                callType: historyController
                                                    .callHistoryList[index]
                                                    .callType,
                                              ));
                                        },
                                        child: Column(
                                          children: [
                                            Card(
                                              elevation: 0,
                                              color: isDark ? darkCardColor : Colors.white,
                                              shape: RoundedRectangleBorder(
                                                side: BorderSide(
                                                    width: 0.3,
                                                    color: isDark ? darkBorderColor : primarylightColor),
                                                borderRadius: BorderRadius.circular(4.w),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Column(
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Container(
                                                              width: 50.w,
                                                              child: Text(
                                                                '${global.formatter.format(historyController.callHistoryList[index].createdAt!)}',
                                                              ),
                                                            ),
                                                            Container(
                                                              width: 30.w,
                                                              child: Text(
                                                                historyController
                                                                    .callHistoryList[
                                                                        index]
                                                                    .callStatus!,
                                                                style: TextStyle(
                                                                    fontSize: 14.sp,
                                                                    fontWeight: FontWeight.w400,
                                                                    color: historyController.callHistoryList[index].callStatus == "rejected" || historyController.callHistoryList[index].callStatus == "Rejected"
                                                                        ? Colors.red
                                                                        : historyController.callHistoryList[index].callStatus == "pending" || historyController.callHistoryList[index].callStatus == "Pending"
                                                                            ? Colors.yellow
                                                                            : Colors.green),
                                                              ).tr(),
                                                            ),
                                                            Container(
                                                              width: 30.w,
                                                              child: global.getSystemFlagValueForLogin(global
                                                                          .systemFlagNameList
                                                                          .walletType) ==
                                                                      "Wallet"
                                                                  ? Text(
                                                                      '${tr('Rate')}: ${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${historyController.callHistoryList[index].callRate == null ? '0' : historyController.callHistoryList[index].callRate == "" ? "0" : historyController.callHistoryList[index].callRate}/min',
                                                                      style: Get
                                                                          .textTheme
                                                                          .bodyLarge!
                                                                          .copyWith(
                                                                        color: Colors
                                                                            .grey,
                                                                        fontSize:
                                                                            12,
                                                                      ),
                                                                    ).tr()
                                                                  : Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          '${tr('Rate')}: ${historyController.callHistoryList[index].callRate == null ? '0' : historyController.callHistoryList[index].callRate == "" ? "0" : historyController.callHistoryList[index].callRate.toString().split(".").first}',
                                                                          style: Get
                                                                              .textTheme
                                                                              .bodyLarge!
                                                                              .copyWith(
                                                                            color:
                                                                                Colors.grey,
                                                                            fontSize:
                                                                                12,
                                                                          ),
                                                                        ).tr(),
                                                                        SizedBox(
                                                                          width:
                                                                              0.6.w,
                                                                        ),
                                                                        Image
                                                                            .network(
                                                                          global.getSystemFlagValueForLogin(global
                                                                              .systemFlagNameList
                                                                              .coinIcon),
                                                                          height:
                                                                              1.6.h,
                                                                          errorBuilder: (context,
                                                                                  error,
                                                                                  stackTrace) =>
                                                                              Image.asset(
                                                                            'assets/images/coin.png',
                                                                            height:
                                                                                1.6.h,
                                                                          ),
                                                                        ),
                                                                        Text(
                                                                            "/min")
                                                                      ],
                                                                    ),
                                                            ),
                                                            Container(
                                                              width: 30.w,
                                                              child: Text(
                                                                '${tr('Duration')}: ${historyController.callHistoryList[index].totalMin == null ? '0' : historyController.callHistoryList[index].totalMin == "" ? "0" : historyController.callHistoryList[index].totalMin}min',
                                                                style: Get
                                                                    .textTheme
                                                                    .bodyLarge!
                                                                    .copyWith(
                                                                  color: Colors
                                                                      .grey,
                                                                  fontSize: 12,
                                                                ),
                                                              ).tr(),
                                                            ),
                                                            Container(
                                                              width: 30.w,
                                                              child: global.getSystemFlagValueForLogin(global
                                                                          .systemFlagNameList
                                                                          .walletType) ==
                                                                      "Wallet"
                                                                  ? Text(
                                                                      '${tr('Deduction')}: ${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${historyController.callHistoryList[index].deduction}',
                                                                      style: Get
                                                                          .textTheme
                                                                          .bodyLarge!
                                                                          .copyWith(
                                                                        color: Colors
                                                                            .grey,
                                                                        fontSize:
                                                                            12,
                                                                      ),
                                                                    ).tr()
                                                                  : Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          '${tr('Deduction')}: ${historyController.callHistoryList[index].deduction.toString().split(".").first}',
                                                                          style: Get
                                                                              .textTheme
                                                                              .bodyLarge!
                                                                              .copyWith(
                                                                            color:
                                                                                Colors.grey,
                                                                            fontSize:
                                                                                12,
                                                                          ),
                                                                        ).tr(),
                                                                        SizedBox(
                                                                          width:
                                                                              1.w,
                                                                        ),
                                                                        Image
                                                                            .network(
                                                                          global.getSystemFlagValueForLogin(global
                                                                              .systemFlagNameList
                                                                              .coinIcon),
                                                                          height:
                                                                              1.6.h,
                                                                          errorBuilder: (context,
                                                                                  error,
                                                                                  stackTrace) =>
                                                                              Image.asset(
                                                                            'assets/images/coin.png',
                                                                            height:
                                                                                1.6.h,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                            ),
                                                          ],
                                                        ),
                                                        SizedBox(
                                                          width: 30.w,
                                                          child: Column(
                                                              children: [
                                                                Text(
                                                                  historyController
                                                                      .callHistoryList[
                                                                          index]
                                                                      .astrologerName!,
                                                                  style: Get
                                                                      .textTheme
                                                                      .bodyLarge!
                                                                      .copyWith(
                                                                          fontWeight: FontWeight
                                                                              .w600,
                                                                          fontSize:
                                                                              15.sp),
                                                                ).tr(),
                                                                SizedBox(
                                                                    height: 12),
                                                                Container(
                                                                  height: 65,
                                                                  width: 65,
                                                                  decoration: BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              7),
                                                                      border: Border.all(
                                                                          color: Get
                                                                              .theme
                                                                              .primaryColor)),
                                                                  child:
                                                                      ClipRRect(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(7),
                                                                    child:
                                                                        CachedNetworkImage(
                                                                      imageUrl:
                                                                          global
                                                                              .buildImageUrl('${historyController.callHistoryList[index].profileImage}'),
                                                                      imageBuilder:
                                                                          (context, imageProvider) =>
                                                                              Container(
                                                                        height:
                                                                            65,
                                                                        width:
                                                                            65,
                                                                        decoration:
                                                                            BoxDecoration(image: DecorationImage(image: imageProvider, fit: BoxFit.cover)),
                                                                      ),
                                                                      placeholder: (context,
                                                                              url) =>
                                                                          const Center(
                                                                              child: CircularProgressIndicator()),
                                                                      errorWidget: (context,
                                                                              url,
                                                                              error) =>
                                                                          Image
                                                                              .asset(
                                                                        Images
                                                                            .deafultUser,
                                                                        fit: BoxFit
                                                                            .cover,
                                                                        height:
                                                                            50,
                                                                        width:
                                                                            40,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ]),
                                                        )
                                                      ],
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                            historyController
                                                            .callMoreDataAvailable ==
                                                        true &&
                                                    !historyController
                                                        .callAllDataLoaded &&
                                                    historyController
                                                                .callHistoryList
                                                                .length -
                                                            1 ==
                                                        index
                                                ? const CircularProgressIndicator()
                                                : const SizedBox(),
                                            index ==
                                                    historyController
                                                            .callHistoryList
                                                            .length -
                                                        1
                                                ? const SizedBox(height: 50)
                                                : const SizedBox()
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            )
                          : (historyController.simmerLoader
                              ? Expanded(child: fakeSkeltonWidget())
                              : Container(
                                  alignment: Alignment.center,
                                  height: 100,
                                  child: const Text('No Call History').tr(),
                                ));
                    },
                  )
                : GetBuilder<HistoryController>(
                    builder: (historyController) {
                      return historyController.scheduleCallHisotry.isNotEmpty
                          ? Expanded(
                              child: ListView.builder(
                                shrinkWrap: true,
                                scrollDirection: Axis.vertical,
                                controller: widget.scrollController,
                                itemCount: historyController
                                    .scheduleCallHisotry.length,
                                itemBuilder: (context, index) {
                                  return Skeletonizer(
                                    enabled: historyController.isloading,
                                    child: Column(
                                      children: [
                                        Card(
                                          elevation: 0,
                                          color: isDark
                                              ? darkCardColor
                                              : Colors.white,
                                          shape: RoundedRectangleBorder(
                                            side: BorderSide(
                                                width: 0.3,
                                                color: isDark
                                                    ? darkBorderColor
                                                    : primarylightColor),
                                            borderRadius:
                                                BorderRadius.circular(4.w),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Column(
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [],
                                                ),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        SizedBox(height: 0.5.h),
                                                        Text(
                                                          "Scheduled Appointment",
                                                          style: TextStyle(
                                                              color: isDark
                                                                  ? textDarkColor
                                                                  : Colors
                                                                      .black87,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700),
                                                        ),
                                                        SizedBox(height: 1.h),
                                                        Container(
                                                          width: 50.w,
                                                          child: Text(
                                                            '${global.formatter.format(historyController.scheduleCallHisotry[index].scheduleDate)}',
                                                            style: TextStyle(
                                                                color: isDark
                                                                    ? textDarkColor
                                                                    : Colors
                                                                        .black87,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500),
                                                          ),
                                                        ),
                                                        buildCountdown(
                                                            historyController
                                                                .scheduleCallHisotry[
                                                                    index]
                                                                .scheduleDate,
                                                            scheduledTime:
                                                                "${historyController.scheduleCallHisotry[index].scheduleTime}"),
                                                        SizedBox(height: 1.h),
                                                        InkWell(
                                                          onTap: () {
                                                            showDialog(
                                                              context: context,
                                                              builder:
                                                                  (BuildContext
                                                                      context) {
                                                                return AlertDialog(
                                                                  shape:
                                                                      RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            15),
                                                                  ),
                                                                  title: Text(
                                                                      "Confirm Delete"),
                                                                  content: Text(
                                                                      "Do you want to delete this item?"),
                                                                  actions: [
                                                                    TextButton(
                                                                      child: Text(
                                                                          "No"),
                                                                      onPressed:
                                                                          () {
                                                                        Navigator.of(context)
                                                                            .pop();
                                                                      },
                                                                    ),
                                                                    ElevatedButton(
                                                                      style: ElevatedButton
                                                                          .styleFrom(
                                                                        backgroundColor:
                                                                            Colors.red,
                                                                      ),
                                                                      child: Text(
                                                                          "Yes"),
                                                                      onPressed:
                                                                          () {
                                                                        Navigator.of(context)
                                                                            .pop();
                                                                        historyController.deleteAppoinment(historyController
                                                                            .scheduleCallHisotry[index]
                                                                            .id
                                                                            .toString());
                                                                      },
                                                                    ),
                                                                  ],
                                                                );
                                                              },
                                                            );
                                                          },
                                                          child: Container(
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                                    horizontal:
                                                                        2.w,
                                                                    vertical:
                                                                        0.5.h),
                                                            decoration: BoxDecoration(
                                                                color:
                                                                    Colors.red,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            30.w)),
                                                            child: Row(
                                                              children: [
                                                                Text(
                                                                  "Delete",
                                                                  style: TextStyle(
                                                                      color: Colors
                                                                          .white),
                                                                ),
                                                                Icon(
                                                                  Icons
                                                                      .delete_forever_outlined,
                                                                  color: Colors
                                                                      .white,
                                                                  size: 17.sp,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      width: 30.w,
                                                      child: Column(children: [
                                                        Text(
                                                          historyController
                                                              .scheduleCallHisotry[
                                                                  index]
                                                              .astrologerName!
                                                              .capitalize
                                                              .toString(),
                                                          style: Get.textTheme
                                                              .bodyLarge!
                                                              .copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  fontSize:
                                                                      15.sp),
                                                        ).tr(),
                                                        SizedBox(height: 12),
                                                        Container(
                                                          height: 65,
                                                          width: 65,
                                                          decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          7),
                                                              border: Border.all(
                                                                  color: Get
                                                                      .theme
                                                                      .primaryColor)),
                                                          child: ClipRRect(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        7),
                                                            child:
                                                                CachedNetworkImage(
                                                              imageUrl: global
                                                                  .buildImageUrl(
                                                                      '${historyController.scheduleCallHisotry[index].profileImage}'),
                                                              imageBuilder:
                                                                  (context,
                                                                          imageProvider) =>
                                                                      Container(
                                                                height: 65,
                                                                width: 65,
                                                                decoration: BoxDecoration(
                                                                    image: DecorationImage(
                                                                        image:
                                                                            imageProvider,
                                                                        fit: BoxFit
                                                                            .cover)),
                                                              ),
                                                              placeholder: (context,
                                                                      url) =>
                                                                  const Center(
                                                                      child:
                                                                          CircularProgressIndicator()),
                                                              errorWidget: (context,
                                                                      url,
                                                                      error) =>
                                                                  Image.asset(
                                                                Images
                                                                    .deafultUser,
                                                                fit: BoxFit
                                                                    .cover,
                                                                height: 50,
                                                                width: 40,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ]),
                                                    )
                                                  ],
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                        index ==
                                                historyController
                                                        .scheduleCallHisotry
                                                        .length -
                                                    1
                                            ? const SizedBox(height: 50)
                                            : const SizedBox()
                                      ],
                                    ),
                                  );
                                },
                              ),
                            )
                          : (historyController.simmerLoader
                              ? Expanded(child: fakeSkeltonWidget())
                              : Container(
                                  alignment: Alignment.center,
                                  height: 100,
                                  child: const Text('No Scheduled Appointments')
                                      .tr(),
                                ));
                    },
                  )
          ],
        ),
      ),
    );
  }
}
