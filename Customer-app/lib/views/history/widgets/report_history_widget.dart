// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/fakeskelton.dart';
import 'package:astrodev_guru_customer/views/view_report.dart';
import 'package:astrodev_guru_customer/widget/NoDataWidget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

class ReportHistoryWidget extends StatefulWidget {
  const ReportHistoryWidget({Key? key}) : super(key: key);

  @override
  State<ReportHistoryWidget> createState() => _ReportHistoryWidgetState();
}

class _ReportHistoryWidgetState extends State<ReportHistoryWidget> {
  final ScrollController reportScrollController = ScrollController();

  @override
  void dispose() {
    reportScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GetBuilder<HistoryController>(
      builder: (historyController) {
        return Column(
          children: [
            historyController.reportHistoryList.isNotEmpty
                ? Container(
                    height: Get.height - 197,
                    child: RefreshIndicator(
                      onRefresh: () async {
                        historyController.reportHistoryList = [];
                        historyController.reportHistoryList.clear();
                        historyController.reportAllDataLoaded = false;
                        historyController.update();
                        await historyController.getReportHistory(
                            global.currentUserId!, false);
                      },
                      child: ListView.builder(
                        controller: reportScrollController,
                        itemCount: historyController.reportHistoryList.length,
                        itemBuilder: (context, index) {
                          return Column(
                            children: [
                              Card(
                                elevation: 0,
                                color: isDark ? darkCardColor : Colors.white,
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                      width: 0.3,
                                      color: isDark
                                          ? darkBorderColor
                                          : primarylightColor),
                                  borderRadius: BorderRadius.circular(4.w),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "${DateFormat("dd MMM yy, hh:mm a").format(historyController.reportHistoryList[index].createdAt!)}",
                                                style: Get.textTheme.bodyMedium!
                                                    .copyWith(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 16.sp,
                                                ),
                                              ),
                                              Text(
                                                '${historyController.reportHistoryList[index].firstName} ${historyController.reportHistoryList[index].lastName}',
                                                style: Get.textTheme.bodyLarge!
                                                    .copyWith(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 16.sp,
                                                  color: isDark
                                                      ? Colors.grey.shade500
                                                      : Colors.black,
                                                ),
                                              ).tr(),
                                              Text(
                                                global.maskMobileNumber(
                                                    historyController
                                                        .reportHistoryList[
                                                            index]
                                                        .contactNo
                                                        .toString()),
                                                style: Get.textTheme.bodyLarge!
                                                    .copyWith(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 16.sp,
                                                  color: isDark
                                                      ? Colors.grey.shade500
                                                      : Colors.black,
                                                ),
                                              ).tr(),
                                              Text(
                                                '${historyController.reportHistoryList[index].title}',
                                                style: Get.textTheme.bodyLarge!
                                                    .copyWith(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 16.sp,
                                                  color: isDark
                                                      ? Colors.grey.shade500
                                                      : Colors.black,
                                                ),
                                              ).tr(),
                                              global.getSystemFlagValueForLogin(
                                                          global
                                                              .systemFlagNameList
                                                              .walletType) ==
                                                      "Wallet"
                                                  ? Text(
                                                      '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${historyController.reportHistoryList[index].reportRate}',
                                                      style: Get
                                                          .textTheme.bodyLarge!
                                                          .copyWith(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontSize: 16.sp,
                                                        color: isDark
                                                            ? Colors
                                                                .grey.shade500
                                                            : Colors.black,
                                                      ),
                                                    )
                                                  : Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          '${historyController.reportHistoryList[index].reportRate}',
                                                          style: Get.textTheme
                                                              .bodyLarge!
                                                              .copyWith(
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize: 16.sp,
                                                            color: isDark
                                                                ? Colors.grey
                                                                    .shade500
                                                                : Colors.black,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          width: 1.w,
                                                        ),
                                                        Image.network(
                                                          global.getSystemFlagValueForLogin(
                                                              global
                                                                  .systemFlagNameList
                                                                  .coinIcon),
                                                          height: 1.6.h,
                                                          errorBuilder: (context,
                                                                  error,
                                                                  stackTrace) =>
                                                              Image.asset(
                                                            'assets/images/coin.png',
                                                            height: 1.6.h,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                              historyController
                                                      .reportHistoryList[index]
                                                      .isFileUpload!
                                                  ? ElevatedButton(
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                              backgroundColor:
                                                                  primarylightColor),
                                                      onPressed: () {
                                                        Get.to(() =>
                                                            ViewReportScreen(
                                                                index: index));
                                                      },
                                                      child: Text(
                                                        "View Report",
                                                        style: Get.textTheme
                                                            .bodyLarge!
                                                            .copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                fontSize: 16.sp,
                                                                color: Colors
                                                                    .white),
                                                      ).tr())
                                                  : const SizedBox()
                                            ],
                                          ),
                                          Column(children: [
                                            Text(
                                              '${historyController.reportHistoryList[index].astrologerName}',
                                              style: Get.textTheme.bodyLarge!
                                                  .copyWith(
                                                      fontWeight:
                                                          FontWeight.w500),
                                            ).tr(),
                                            const SizedBox(
                                              height: 12,
                                            ),
                                            Center(
                                              child: Container(
                                                height: 65,
                                                width: 65,
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            7),
                                                    border: Border.all(
                                                        width: 0.3,
                                                        color: isDark
                                                            ? primarylightColor
                                                                .withValues(
                                                                    alpha: 0.5)
                                                            : Get.theme
                                                                .primaryColor)),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(7),
                                                  child: CachedNetworkImage(
                                                    fit: BoxFit.cover,
                                                    alignment:
                                                        Alignment.topCenter,
                                                    imageUrl: global.buildImageUrl(
                                                        '${historyController.reportHistoryList[index].profileImage}'),
                                                    placeholder: (context,
                                                            url) =>
                                                        const Center(
                                                            child:
                                                                CircularProgressIndicator()),
                                                    errorWidget:
                                                        (context, url, error) =>
                                                            Image.asset(
                                                      Images.deafultUser,
                                                      fit: BoxFit.cover,
                                                      height: 50,
                                                      width: 40,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ])
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              historyController.reportMoreDataAvailable ==
                                          true &&
                                      !historyController.reportAllDataLoaded &&
                                      historyController
                                                  .reportHistoryList.length -
                                              1 ==
                                          index
                                  ? const CircularProgressIndicator()
                                  : const SizedBox(),
                              index ==
                                      historyController
                                              .reportHistoryList.length -
                                          1
                                  ? const SizedBox(
                                      height: 50,
                                    )
                                  : const SizedBox()
                            ],
                          );
                        },
                      ),
                    ),
                  )
                : historyController.simmerLoader
                    ? fakeSkeltonWidget()
                    : SizedBox(
                        height: Get.height - 197,
                        child: NoDataWidget(
                          title: "Report history not available",
                        ),
                      )
          ],
        );
      },
    );
  }
}
