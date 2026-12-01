// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/controllers/splashController.dart';
import 'package:astrodev_guru_customer/controllers/walletController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/addMoneyToWallet.dart';
import 'package:astrodev_guru_customer/views/fakeskelton.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

class WalletHistoryWidget extends StatefulWidget {
  const WalletHistoryWidget({Key? key}) : super(key: key);

  @override
  State<WalletHistoryWidget> createState() => _WalletHistoryWidgetState();
}

class _WalletHistoryWidgetState extends State<WalletHistoryWidget> {
  final ScrollController walletScrollController = ScrollController();
  final ScrollController paymentScrollController = ScrollController();

  final walletcontroller = Get.find<WalletController>();
  final historyController = Get.find<HistoryController>();

  @override
  void dispose() {
    walletScrollController.dispose();
    paymentScrollController.dispose();
    super.dispose();
  }

  String convertSecondsToMinutes(String seconds) {
    int? totalSeconds = int.tryParse(seconds);
    if (totalSeconds == null) {
      return 'Invalid input. Please enter a valid number.';
    }
    int minutes = totalSeconds ~/ 60; // Integer division
    int remainingSeconds = totalSeconds % 60; // Remainder
    return '$minutes min $remainingSeconds sec';
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    String totalmin = '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(3.w),
          margin: EdgeInsets.all(1.w),
          decoration: BoxDecoration(
            color: isDark ? primarylightColor : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300, width: 0.3),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: Text(
                  global.getSystemFlagValueForLogin(
                              global.systemFlagNameList.walletType) ==
                          "Wallet"
                      ? 'Available Balance'
                      : 'Available Coin',
                  style: Get.theme.primaryTextTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 18.sp,
                    color: Colors.black,
                  ),
                ).tr(),
              ),
              GetBuilder<SplashController>(builder: (splashController) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    global.splashController.currentUser?.walletAmount != null
                        ? (global.getSystemFlagValueForLogin(
                                    global.systemFlagNameList.walletType) ==
                                "Wallet"
                            ? Container(
                                padding: EdgeInsets.symmetric(horizontal: 2.w),
                                child: Text(
                                  '${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)}${global.splashController.currentUser?.walletAmount.toString()}',
                                  style: Get.theme.primaryTextTheme.bodyMedium!
                                      .copyWith(
                                          fontSize: 20.sp,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w800),
                                ),
                              )
                            : Container(
                                padding: EdgeInsets.symmetric(horizontal: 2.w),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${global.splashController.currentUser?.walletAmount.toString().split(".").first}',
                                      style: Get
                                          .theme
                                          .primaryTextTheme
                                          .bodyMedium!
                                          .copyWith(
                                              fontSize: 20.sp,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w800),
                                    ),
                                    SizedBox(
                                      width: 1.w,
                                    ),
                                    Image.network(
                                      global.getSystemFlagValueForLogin(
                                          global.systemFlagNameList.coinIcon),
                                      height: 3.h,
                                      errorBuilder: (context, error, stackTrace) =>
                                          Image.asset(
                                        'assets/images/coin.png',
                                        height: 3.h,
                                      ),
                                    )
                                  ],
                                ),
                              ))
                        : SizedBox(),
                    GestureDetector(
                      onTap: () async {
                        global.showOnlyLoaderDialog(context);
                        await Future.wait<void>([
                          global.splashController.getCurrentUserData(),
                          walletcontroller.getAmount(),
                        ]);
                        global.hideLoader();
                        Get.to(() => AddmoneyToWallet());
                      },
                      child: Container(
                        width: 100,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Get.theme.primaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Recharge',
                          style: Get.theme.primaryTextTheme.titleSmall!.copyWith(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ).tr(),
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
        SizedBox(height: 15),
        Container(
          height: 35,
          child: TabBar(
            controller: historyController.tabControllerHistory,
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
            dividerColor: Colors.transparent,
            indicator: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.fromARGB(255, 0, 4, 255),
                    Color.fromARGB(255, 255, 5, 5),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30.w)),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey.shade600,
            labelStyle: Get.theme.primaryTextTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: Get.theme.primaryTextTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w400,
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 1),
            onTap: (i) async {
              global.showOnlyLoaderDialog(context);
              historyController.paymentAllDataLoaded = false;
              historyController.update();
              historyController.walletTransactionList = [];
              historyController.walletAllDataLoaded = false;
              historyController.update();
              Future.wait<void>([
                historyController.getPaymentLogs(global.currentUserId!, false),
                historyController.getWalletTransaction(global.currentUserId!, false)
              ]);
              global.hideLoader();
            },
            tabs: [
              Tab(
                child: Text(
                  'Wallet Transaction',
                  style: TextStyle(
                    fontSize: 16.sp,
                  ),
                ).tr(),
              ),
              Tab(
                child: Text(
                  'Payment Logs',
                  style: TextStyle(
                    fontSize: 16.sp,
                  ),
                ).tr(),
              ),
            ],
          ),
        ),
        GetBuilder<HistoryController>(
          builder: (historyController) {
            return Container(
              margin: EdgeInsets.only(top: 15),
              height: 80.h,
              child: TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  controller: historyController.tabControllerHistory,
                  children: [
                    historyController.walletTransactionList.isNotEmpty
                        ? RefreshIndicator(
                            onRefresh: () async {
                              historyController.walletTransactionList = [];
                              historyController.walletTransactionList.clear();
                              historyController.walletAllDataLoaded = false;
                              historyController.update();
                              await historyController.getWalletTransaction(
                                  global.currentUserId!, false);
                            },
                            child: ListView.separated(
                              separatorBuilder: (context, index) => Container(
                                padding: EdgeInsets.symmetric(horizontal: 3.w),
                                child: Divider(
                                  color: isDark ? darkCardColor : Colors.grey.shade100,
                                  height: 0.2,
                                ),
                              ),
                              controller: walletScrollController,
                              shrinkWrap: false,
                              itemCount: historyController.walletTransactionList.length,
                              itemBuilder: (context, i) {
                                return Column(
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.all(2.w),
                                      margin: EdgeInsets.all(1.w),
                                      decoration: BoxDecoration(
                                        color: isDark ? darkCardColor : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: isDark ? darkBorderColor : Colors.grey.shade300,
                                            width: 0.3),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Container(
                                                width: Get.width - 120,
                                                child: historyController.walletTransactionList.length == 0
                                                    ? Center(child: SizedBox())
                                                    : Text(
                                                        historyController.walletTransactionList[i].transactionType == 'astromallOrder'
                                                            ? '${historyController.walletTransactionList[i].transactionType}'
                                                            : historyController.walletTransactionList[i].transactionType == 'Gift'
                                                                ? 'Send ${historyController.walletTransactionList[i].transactionType} to ${historyController.walletTransactionList[i].name}'
                                                                : historyController.walletTransactionList[i].transactionType == 'Report'
                                                                    ? 'Report Request to ${historyController.walletTransactionList[i].name}'
                                                                    : historyController.walletTransactionList[i].transactionType == 'KundliView'
                                                                        ? '${historyController.walletTransactionList[i].transactionType}'
                                                                        : historyController.walletTransactionList[i].transactionType == "Cashback"
                                                                            ? "${historyController.walletTransactionList[i].transactionType}"
                                                                            : historyController.walletTransactionList[i].transactionType == "pujaOrder"
                                                                                ? 'Puja Ordered'
                                                                                : historyController.walletTransactionList[i].transactionType == "Referral"
                                                                                    ? 'Referral bonus '
                                                                                    : historyController.walletTransactionList[i].transactionType == "pujaRefund"
                                                                                        ? 'Puja Refund'
                                                                                        : historyController.walletTransactionList[i].transactionType == "aiChat"
                                                                                            ? historyController.AichatHistoryList.isNotEmpty
                                                                                                ? 'AI Chat ${i < historyController.AichatHistoryList.length ? totalmin = convertSecondsToMinutes('${historyController.AichatHistoryList[i].chatDuration}') : ''}'
                                                                                                : 'AI Chat'
                                                                                            : '${historyController.walletTransactionList[i].transactionType} with ${historyController.walletTransactionList[i].name} for ${historyController.walletTransactionList[i].totalMin} minutes',
                                                        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500, color: isDark ? textDarkColor : textLightColor),
                                                      ).tr(),
                                              ),
                                              historyController.walletTransactionList.isEmpty
                                                  ? Container()
                                                  : (global.getSystemFlagValueForLogin(global.systemFlagNameList.walletType) == "Wallet"
                                                      ? Expanded(
                                                          child: Text(
                                                            '${historyController.walletTransactionList[i].isCredit! ? "+" : "-"} ${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${historyController.walletTransactionList[i].amount}',
                                                            style: TextStyle(
                                                              fontSize: 13,
                                                              color: historyController.walletTransactionList[i].isCredit! ? Colors.redAccent : Colors.green,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                          ),
                                                        )
                                                      : Row(
                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                          children: [
                                                            Text(
                                                              '${historyController.walletTransactionList[i].isCredit! ? "+" : "-"} ${historyController.walletTransactionList[i].amount.toString().split(".").first}',
                                                              style: TextStyle(
                                                                fontSize: 13,
                                                                color: historyController.walletTransactionList[i].isCredit! ? Colors.green : Colors.redAccent,
                                                                fontWeight: FontWeight.bold,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              width: 1.w,
                                                            ),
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
                                                        ))
                                            ],
                                          ),
                                          historyController.walletTransactionList.isEmpty
                                              ? Container()
                                              : Text(
                                                  '${global.formatter.format(historyController.walletTransactionList[i].createdAt ?? DateTime.now())}',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                        ],
                                      ),
                                    ),
                                    historyController.walletMoreDataAvailable == true &&
                                            !historyController.walletAllDataLoaded &&
                                            historyController.walletTransactionList.length - 1 == i
                                        ? const CircularProgressIndicator()
                                        : const SizedBox(),
                                    i == historyController.walletTransactionList.length - 1
                                        ? const SizedBox(height: 50)
                                        : const SizedBox()
                                  ],
                                );
                              },
                            ),
                          )
                        : (historyController.simmerLoader
                            ? fakeSkeltonWidget()
                            : Center(child: Image.asset(Images.noData))),
                    historyController.paymentLogsList.isNotEmpty || historyController.paymentLogsList.length != 0
                        ? Container(
                            child: RefreshIndicator(
                            onRefresh: () async {
                              historyController.paymentLogsList = [];
                              historyController.paymentLogsList.clear();
                              historyController.paymentAllDataLoaded = false;
                              historyController.update();
                              await historyController.getPaymentLogs(global.currentUserId!, false);
                            },
                            child: ListView.separated(
                              separatorBuilder: (context, index) => Container(
                                padding: EdgeInsets.symmetric(horizontal: 3.w),
                                child: Divider(
                                  color: isDark ? darkBorderColor : Colors.grey.shade300,
                                  height: 0.2,
                                ),
                              ),
                              controller: paymentScrollController,
                              itemCount: historyController.paymentLogsList.length,
                              itemBuilder: (context, ind) {
                                return Column(
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.all(2.w),
                                      margin: EdgeInsets.all(1.w),
                                      decoration: BoxDecoration(
                                        color: isDark ? darkCardColor : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: isDark ? darkBorderColor : Colors.grey.shade300, width: 0.8),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                historyController.paymentLogsList[ind].paymentFor == "puja" ? "Puja Order" : 'Recharge',
                                                style: TextStyle(
                                                  fontSize: 16.sp,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ).tr(),
                                              global.getSystemFlagValueForLogin(global.systemFlagNameList.walletType) == "Wallet"
                                                  ? Text(
                                                      '+${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${historyController.paymentLogsList[ind].amount}',
                                                      style: TextStyle(
                                                        fontSize: 16.sp,
                                                        color: isDark ? textDarkColor : Colors.black87,
                                                        fontWeight: FontWeight.w400,
                                                      ),
                                                    )
                                                  : Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          '${historyController.paymentLogsList[ind].amount.toString().split(".").first}',
                                                          style: TextStyle(
                                                            fontSize: 16.sp,
                                                            color: isDark ? textDarkColor : Colors.black87,
                                                            fontWeight: FontWeight.w400,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          width: 1.w,
                                                        ),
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
                                                    )
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '${DateFormat('dd-MMM-yy').format(historyController.paymentLogsList[ind].createdAt!)}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              historyController.paymentLogsList[ind].orderId != "null" && historyController.paymentLogsList[ind].orderId != null
                                                  ? Text(
                                                      '# ${historyController.paymentLogsList[ind].orderId}',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.grey,
                                                      ),
                                                    )
                                                  : SizedBox(),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.end,
                                                children: [
                                                  Icon(
                                                    historyController.paymentLogsList[ind].paymentStatus == "failed" || historyController.paymentLogsList[ind].paymentStatus == "Failed"
                                                        ? Icons.error
                                                        : Icons.check_circle,
                                                    size: 13,
                                                    color: historyController.paymentLogsList[ind].paymentStatus == "failed" || historyController.paymentLogsList[ind].paymentStatus == "Failed"
                                                        ? Colors.red
                                                        : Colors.green,
                                                  ),
                                                  SizedBox(width: 1.w),
                                                  Text(
                                                    "${historyController.paymentLogsList[ind].paymentStatus}",
                                                    style: TextStyle(fontSize: 13, color: historyController.paymentLogsList[ind].paymentStatus == "failed" || historyController.paymentLogsList[ind].paymentStatus == "Failed" ? Colors.red : Colors.green),
                                                  ).tr()
                                                ],
                                              )
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                    historyController.paymentMoreDataAvailable == true &&
                                            !historyController.paymentAllDataLoaded &&
                                            historyController.paymentLogsList.length - 1 == ind
                                        ? const CircularProgressIndicator()
                                        : const SizedBox(),
                                    ind == historyController.paymentLogsList.length - 1
                                        ? const SizedBox(
                                            height: 50,
                                          )
                                        : const SizedBox()
                                  ],
                                );
                              },
                            ),
                          ))
                        : (historyController.simmerLoader
                            ? fakeSkeltonWidget()
                            : Center(child: Image.asset(Images.noData)))
                  ]),
            );
          },
        )
      ],
    );
  }
}
