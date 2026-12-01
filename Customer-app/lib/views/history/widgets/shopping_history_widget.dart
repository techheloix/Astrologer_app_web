// ignore_for_file: deprecated_member_use

import 'dart:developer';
import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/fakeskelton.dart';
import 'package:astrodev_guru_customer/widget/NoDataWidget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

class ShoppingHistoryWidget extends StatefulWidget {
  const ShoppingHistoryWidget({Key? key}) : super(key: key);

  @override
  State<ShoppingHistoryWidget> createState() => _ShoppingHistoryWidgetState();
}

class _ShoppingHistoryWidgetState extends State<ShoppingHistoryWidget> {
  final ScrollController historyScrollController = ScrollController();

  @override
  void dispose() {
    historyScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GetBuilder<HistoryController>(
      builder: (historyController) {
        return Column(children: [
          historyController.astroMallHistoryList.isNotEmpty
              ? Container(
                  height: Get.height - 197,
                  child: RefreshIndicator(
                    onRefresh: () async {
                      historyController.astroMallHistoryList = [];
                      historyController.astroMallHistoryList.clear();
                      historyController.isAllDataLoaded = false;
                      historyController.update();
                      await historyController.getAstroMall(
                          global.currentUserId!, false);
                    },
                    child: ListView.builder(
                      controller: historyScrollController,
                      itemCount: historyController.astroMallHistoryList.length,
                      itemBuilder: (context, inx) {
                        final address = [
                          historyController.astroMallHistoryList[inx].flatNo,
                          historyController.astroMallHistoryList[inx].city,
                          historyController.astroMallHistoryList[inx].state,
                          historyController.astroMallHistoryList[inx].country,
                          historyController.astroMallHistoryList[inx].pincode,
                        ]
                            .where((e) =>
                                e != null && e.toString().trim().isNotEmpty)
                            .join(', ');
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
                                      children: [],
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 40.w,
                                              child: Text(
                                                historyController
                                                    .astroMallHistoryList[inx]
                                                    .productName!,
                                                style: Get.textTheme.bodyLarge!
                                                    .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ).tr(),
                                            ),
                                            Text(
                                              '${historyController.astroMallHistoryList[inx].orderAddressName}',
                                              style: TextStyle(),
                                            ).tr(),
                                            Text(
                                              '${global.formatter.format(historyController.astroMallHistoryList[inx].createdAt!)}',
                                              style: TextStyle(
                                                color: isDark
                                                    ? Colors.grey.shade500
                                                    : Colors.black,
                                                fontSize: 12,
                                              ),
                                            ).tr(),
                                            address.isEmpty
                                                ? SizedBox.shrink()
                                                : Text(
                                                    '$address',
                                                    overflow: TextOverflow.clip,
                                                    style: TextStyle(
                                                      fontSize: 12,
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
                                                    '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${historyController.astroMallHistoryList[inx].totalPayable}',
                                                    style: Get
                                                        .textTheme.bodyMedium!
                                                        .copyWith(
                                                      fontSize: 13,
                                                      color: isDark
                                                          ? Colors.grey.shade500
                                                          : Colors.black,
                                                    ),
                                                  )
                                                : Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        ' ${historyController.astroMallHistoryList[inx].totalPayable.toString().split(".").first}',
                                                        style: Get.textTheme
                                                            .bodyMedium!
                                                            .copyWith(
                                                          color: isDark
                                                              ? Colors
                                                                  .grey.shade500
                                                              : Colors.black,
                                                          fontSize: 13,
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
                                            Row(
                                              children: [
                                                Text(
                                                  'Order Status: ',
                                                  style: Get
                                                      .textTheme.bodyMedium!
                                                      .copyWith(
                                                    fontSize: 13,
                                                    color: isDark
                                                        ? Colors.grey.shade500
                                                        : Colors.black,
                                                  ),
                                                ).tr(),
                                                Text(
                                                  historyController
                                                      .astroMallHistoryList[inx]
                                                      .orderStatus!
                                                      .toUpperCase(),
                                                  style: TextStyle(
                                                      fontSize: 13,
                                                      color: historyController
                                                                  .astroMallHistoryList[
                                                                      inx]
                                                                  .orderStatus! ==
                                                              "Cancelled"
                                                          ? Colors.orange
                                                          : historyController
                                                                      .astroMallHistoryList[
                                                                          inx]
                                                                      .orderStatus! ==
                                                                  "Pending"
                                                              ? Colors.red
                                                              : Colors.green),
                                                ).tr(),
                                              ],
                                            ),
                                            SizedBox(
                                              height: 1.h,
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                historyController
                                                                .astroMallHistoryList[
                                                                    inx]
                                                                .orderStatus ==
                                                            'Pending' ||
                                                        historyController
                                                                .astroMallHistoryList[
                                                                    inx]
                                                                .orderStatus ==
                                                            "Confirmed"
                                                    ? SizedBox(
                                                        height: 30,
                                                        child: ElevatedButton(
                                                            style: ElevatedButton
                                                                .styleFrom(
                                                                    backgroundColor:
                                                                        primarylightColor),
                                                            onPressed:
                                                                () async {
                                                              global
                                                                  .showOnlyLoaderDialog(
                                                                      context);
                                                              await historyController
                                                                  .cancleOrder(
                                                                      historyController
                                                                          .astroMallHistoryList[
                                                                              inx]
                                                                          .id!);
                                                              global
                                                                  .hideLoader();
                                                            },
                                                            child: Text(
                                                              "Cancel Order",
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white),
                                                            ).tr()),
                                                      )
                                                    : const SizedBox(),
                                                InkWell(
                                                    onTap: () async {
                                                      SharedPreferences sp =
                                                          await SharedPreferences
                                                              .getInstance();

                                                      print(
                                                          'invoice link is ${historyController.astroMallHistoryList[inx].invoiceLink}');
                                                      String token =
                                                          sp.getString(
                                                                  "token") ??
                                                              "invalid token";
                                                      print(
                                                          'invoice token is $token');
                                                      String finalUrl =
                                                          "${historyController.astroMallHistoryList[inx].invoiceLink}?token=$token";
                                                      log('invoice finalUrl is $finalUrl');

                                                      if (await canLaunch(
                                                          finalUrl)) {
                                                        await launchUrl(
                                                          mode: LaunchMode
                                                              .externalApplication,
                                                          Uri.parse(finalUrl),
                                                        );
                                                      } else {
                                                        print(
                                                            "error in laucnhing url");
                                                      }
                                                    },
                                                    child: Icon(Icons.download))
                                              ],
                                            )
                                          ],
                                        ),
                                        Column(children: [
                                          Container(
                                            height: 65,
                                            width: 65,
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(7),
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
                                                alignment: Alignment.topCenter,
                                                imageUrl: global.buildImageUrl(
                                                    '${historyController.astroMallHistoryList[inx].productImage}'),
                                                placeholder: (context, url) =>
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
                                        ])
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                            historyController.isMoreDataAvailable == true &&
                                    !historyController.isAllDataLoaded &&
                                    historyController
                                                .astroMallHistoryList.length -
                                            1 ==
                                        inx
                                ? const CircularProgressIndicator()
                                : const SizedBox(),
                            inx ==
                                    historyController
                                            .astroMallHistoryList.length -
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
              : (historyController.simmerLoader
                  ? fakeSkeltonWidget()
                  : SizedBox(
                      height: Get.height - 197,
                      child: NoDataWidget(
                        title: "Shopping history not available",
                      )))
        ]);
      },
    );
  }
}
