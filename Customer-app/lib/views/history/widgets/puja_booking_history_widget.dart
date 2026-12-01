// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/utils_services.dart';
import 'package:astrodev_guru_customer/views/fakeskelton.dart';
import 'package:astrodev_guru_customer/widget/NoDataWidget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

class PujaBookingHistoryWidget extends StatelessWidget {
  final ScrollController scrollController;
  const PujaBookingHistoryWidget({Key? key, required this.scrollController}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(children: [
      GetBuilder<HistoryController>(builder: (historyController) {
        return historyController.pujaHistoryList.isNotEmpty
            ? ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(), // Since it is nested in SingleChildScrollView of main history screen
                scrollDirection: Axis.vertical,
                controller: scrollController,
                itemCount: historyController.pujaHistoryList.length,
                itemBuilder: (context, index) {
                  return Skeletonizer(
                    enabled: historyController.isloading,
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
                          child: Container(
                            padding: EdgeInsets.all(3.w),
                            child: Column(
                              children: [
                                SizedBox(height: 1.w),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    historyController.pujaHistoryList[index].pujaOrderStatus!.contains('completed')
                                        ? Text(
                                            'Puja Completed',
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ).tr()
                                        : (historyController.pujaHistoryList[index].pujaLink?.contains('http') ?? false)
                                            ? Text(
                                                "Join Puja",
                                                style: TextStyle(
                                                  fontSize: 18.sp,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ).tr()
                                            : Text(
                                                "${historyController.pujaHistoryList[index].pujaLink ?? ''}",
                                                style: TextStyle(
                                                  fontSize: 18.sp,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                    SizedBox(width: 2),
                                    InkWell(
                                      onTap: historyController.pujaHistoryList[index].pujaLink == null ||
                                              historyController.pujaHistoryList[index].pujaLink!.isEmpty ||
                                              historyController.pujaHistoryList[index].pujaLink!.contains('Completed')
                                          ? () {
                                              AppServices.showMaterialBanner(
                                                  backgroundColor: Colors.green,
                                                  context: context,
                                                  message: 'This Puja is Completed Successfully');
                                            }
                                          : historyController.pujaHistoryList[index].pujaLink!.contains('Link will be available soon')
                                              ? () {
                                                  AppServices.showMaterialBanner(
                                                      backgroundColor: Colors.orange,
                                                      context: context,
                                                      message: 'Link will be available soon');
                                                }
                                              : () {
                                                  launchUrl(Uri.parse(historyController.pujaHistoryList[index].pujaLink!));
                                                },
                                      child: historyController.pujaHistoryList[index].pujaOrderStatus!.contains('placed') &&
                                              historyController.pujaHistoryList[index].pujaEndDatetime!.isBefore(DateTime.now())
                                          ? historyController.pujaHistoryList[index].puja_refund_status == 1
                                              ? InkWell(
                                                  onTap: () {
                                                    AppServices.showMaterialBanner(
                                                        backgroundColor: Colors.green,
                                                        context: context,
                                                        message: 'Refund has been processed');
                                                  },
                                                  child: Container(
                                                    padding: EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
                                                    decoration: BoxDecoration(
                                                      color: historyController.pujaHistoryList[index].puja_refund_status == 1 ? Colors.grey : Colors.white,
                                                      border: Border.all(
                                                        color: Colors.orange.shade300,
                                                        width: 0.3,
                                                      ),
                                                      borderRadius: BorderRadius.circular(30.w),
                                                    ),
                                                    child: Text(
                                                      'Refunded',
                                                      style: TextStyle(
                                                        fontSize: 14.sp,
                                                        fontWeight: FontWeight.w600,
                                                        color: historyController.pujaHistoryList[index].puja_refund_status == 1 ? Colors.white : Colors.green.shade700,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : InkWell(
                                                  onTap: () async {
                                                    global.showOnlyLoaderDialog(context);
                                                    await historyController.applyforRefund(historyController.pujaHistoryList[index].id);
                                                    global.hideLoader();
                                                  },
                                                  child: Container(
                                                    padding: EdgeInsets.symmetric(horizontal: 7.0, vertical: 5.0),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      border: Border.all(
                                                        color: Colors.orange.shade300,
                                                        width: 0.5,
                                                      ),
                                                      borderRadius: BorderRadius.circular(30.w),
                                                      gradient: LinearGradient(
                                                        begin: Alignment.topCenter,
                                                        end: Alignment.bottomCenter,
                                                        colors: [
                                                          Colors.green.shade50,
                                                          Colors.green.shade200
                                                        ],
                                                      ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons.assignment_return_outlined,
                                                          size: 17,
                                                          color: Colors.green.shade700,
                                                        ),
                                                        SizedBox(width: 3),
                                                        Text(
                                                          'Get Refund',
                                                          style: TextStyle(
                                                            fontSize: 13.sp,
                                                            fontWeight: FontWeight.w500,
                                                            color: Colors.green.shade700,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                )
                                          : Icon(
                                              historyController.pujaHistoryList[index].pujaLink == null ||
                                                      historyController.pujaHistoryList[index].pujaLink!.isEmpty ||
                                                      historyController.pujaHistoryList[index].pujaOrderStatus!.contains('completed')
                                                  ? Icons.check_circle_outline_outlined
                                                  : historyController.pujaHistoryList[index].pujaLink!.contains('Link will be available soon')
                                                      ? Icons.link_outlined
                                                      : Icons.video_call_outlined,
                                              size: 20.sp,
                                              color: Colors.green),
                                    ),
                                    historyController.pujaHistoryList[index].pujaLink!.contains('Completed') ||
                                            historyController.pujaHistoryList[index].pujaLink!.contains('Link will be available soon') ||
                                            historyController.pujaHistoryList[index].pujaLink == null ||
                                            historyController.pujaHistoryList[index].pujaLink!.isEmpty
                                        ? SizedBox()
                                        : InkWell(
                                            onTap: () {
                                              global.commonShareMethod(
                                                  title: "\n\nJoin Pooja: ${historyController.pujaHistoryList[index].pujaLink!}");
                                            },
                                            borderRadius: BorderRadius.circular(10),
                                            child: Container(
                                              padding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                                              child: Icon(
                                                  Icons.share,
                                                  color: isDark ? textDarkColor : Colors.blueAccent,
                                                  size: 18.sp),
                                            ),
                                          ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '${historyController.pujaHistoryList[index].pujaName}',
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2.w),
                                Container(
                                  padding: EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          '${historyController.pujaHistoryList[index].packageName ?? 'Price'}',
                                          style: Get.theme.primaryTextTheme.bodySmall!.copyWith(
                                            fontSize: 16.sp,
                                            color: isDark ? Colors.grey.shade500 : Colors.black87,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      global.getSystemFlagValueForLogin(global.systemFlagNameList.walletType) == "Wallet"
                                          ? Text(
                                              '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${historyController.pujaHistoryList[index].orderTotalPrice}',
                                              style: Get.theme.primaryTextTheme.bodyLarge!.copyWith(
                                                color: isDark ? Colors.grey.shade500 : Colors.black87,
                                              ),
                                            )
                                          : Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  '${historyController.pujaHistoryList[index].orderTotalPrice}',
                                                  style: Get.theme.primaryTextTheme.bodyLarge!.copyWith(
                                                    color: isDark ? Colors.grey.shade500 : Colors.black87,
                                                  ),
                                                ),
                                                SizedBox(width: 1.w),
                                                Image.network(
                                                  global.getSystemFlagValueForLogin(global.systemFlagNameList.coinIcon),
                                                  height: 1.6.h,
                                                  errorBuilder: (context, error, stackTrace) =>
                                                      Image.asset(
                                                    'assets/images/coin.png',
                                                    height: 1.6.h,
                                                  ),
                                                )
                                              ],
                                            ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'Order Status',
                                          style: Get.theme.primaryTextTheme.bodySmall!.copyWith(
                                            color: isDark ? Colors.grey.shade500 : Colors.black87,
                                          ),
                                        ).tr(),
                                      ),
                                      SizedBox(width: 2),
                                      Text(
                                        '${global.capitalizeFirstLetter(historyController.pujaHistoryList[index].pujaOrderStatus)}',
                                        style: Get.theme.primaryTextTheme.bodySmall!.copyWith(
                                          color: isDark ? Colors.grey.shade500 : Colors.black87,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'Puja Start Date',
                                          style: Get.theme.primaryTextTheme.bodySmall!.copyWith(
                                            color: isDark ? Colors.grey.shade500 : Colors.black87,
                                          ),
                                        ).tr(),
                                      ),
                                      SizedBox(width: 2.w),
                                      Text(
                                        '${DateFormat('dd-MMM-yy hh:mm').format(historyController.pujaHistoryList[index].pujaStartDatetime!)}',
                                        style: Get.theme.primaryTextTheme.bodySmall!.copyWith(
                                          color: isDark ? Colors.grey.shade500 : Colors.black87,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'Duration ',
                                          style: Get.theme.primaryTextTheme.bodySmall!.copyWith(
                                            color: isDark ? Colors.grey.shade500 : Colors.black87,
                                          ),
                                        ).tr(),
                                      ),
                                      SizedBox(width: 2.w),
                                      Text(
                                        '${historyController.pujaHistoryList[index].puja_duration} min',
                                        style: Get.theme.primaryTextTheme.bodySmall!.copyWith(
                                          color: isDark ? Colors.grey.shade500 : Colors.black87,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        index == historyController.pujaHistoryList.length - 1
                            ? const SizedBox(
                                height: 50,
                              )
                            : const SizedBox()
                      ],
                    ),
                  );
                },
              )
            : (historyController.simmerLoader
                ? fakeSkeltonWidget()
                : Container(
                    alignment: Alignment.center,
                    height: Get.height - 197,
                    child: NoDataWidget(
                      title: "Pooja History Not Found",
                    )));
      }),
      SizedBox(height: 8.h),
    ]);
  }
}
