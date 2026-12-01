// ignore_for_file: must_be_immutable, deprecated_member_use

import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import 'package:astrodev_guru_customer/controllers/callController.dart';
import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/widget/drawerWidget.dart';
import 'package:astrodev_guru_customer/widget/recommendedAstrologerWidget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/views/history/widgets/wallet_history_widget.dart';
import 'package:astrodev_guru_customer/views/history/widgets/puja_booking_history_widget.dart';
import 'package:astrodev_guru_customer/views/history/widgets/call_history_widget.dart';
import 'package:astrodev_guru_customer/views/history/widgets/chat_history_widget.dart';
import 'package:astrodev_guru_customer/views/history/widgets/ai_chat_history_widget.dart';
import 'package:astrodev_guru_customer/views/history/widgets/shopping_history_widget.dart';
import 'package:astrodev_guru_customer/views/history/widgets/report_history_widget.dart';

class HistoryScreen extends StatefulWidget {
  int currentIndex;
  HistoryScreen({Key? key, this.currentIndex = 0}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final bottomNavigationController = Get.find<BottomNavigationController>();
  final historyController = Get.find<HistoryController>();
  final callController = Get.find<CallController>();
  final callScrollController = ScrollController();
  int index = 0;

  @override
  void initState() {
    super.initState();
    init();
  }

  init() {
    index = widget.currentIndex;
    if (index != 0) {
      callController.setTabIndex(index);
      index = 0;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      paginateTask();
    });
  }

  void paginateTask() {
    callScrollController.addListener(() async {
      if (callScrollController.position.pixels ==
              callScrollController.position.maxScrollExtent &&
          !historyController.callAllDataLoaded &&
          !historyController.callMoreDataAvailable) {
        historyController.callMoreDataAvailable = true;
        historyController.update();
        await historyController.getCallHistory(global.currentUserId!, true);
      }
    });
  }

  @override
  void dispose() {
    callScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return WillPopScope(
      onWillPop: () async {
        bottomNavigationController.setBottomIndex(0, 1);
        return false;
      },
      child: Scaffold(
        drawer: DrawerWidget(),
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 2.w),
              GetBuilder<CallController>(builder: (callController) {
                return Container(
                  margin: EdgeInsets.only(bottom: 5),
                  height: 30,
                  child: TabBar(
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    tabAlignment: TabAlignment.start,
                    dividerColor: Colors.transparent,
                    controller: callController.tabController,
                    isScrollable: true,
                    indicator: BoxDecoration(
                        color: isDark
                            ? primarylightColor.withValues(alpha: 0.2)
                            : Get.theme.primaryColor,
                        borderRadius: BorderRadius.circular(30.w)),
                    labelColor: isDark ? primarylightColor : Colors.white,
                    unselectedLabelColor: Colors.grey.shade600,
                    labelStyle: Get.theme.primaryTextTheme.titleMedium
                        ?.copyWith(
                            fontWeight: FontWeight.w600, fontSize: 16.sp),
                    unselectedLabelStyle:
                        Get.theme.primaryTextTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelPadding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                    onTap: (index) async {
                      callController.setTabIndex(index);
                      if (index == 0) {
                        historyController.paymentAllDataLoaded = false;
                        historyController.update();
                        historyController.walletTransactionList = [];
                        historyController.walletAllDataLoaded = false;
                        historyController.update();
                        Future.wait<void>([
                          global.splashController.getCurrentUserData(),
                          historyController.getPaymentLogs(
                              global.currentUserId!, true),
                          historyController.getWalletTransaction(
                              global.currentUserId!, false)
                        ]);
                      } else if (index == 1) {
                        await historyController.getPujaBooking(
                            global.currentUserId!, false);
                        historyController.update();
                      } else if (index == 2) {
                        historyController.callHistoryList = [];
                        historyController.callHistoryList.clear();
                        historyController.scheduleCallHisotry = [];
                        historyController.scheduleCallHisotry.clear();
                        historyController.callAllDataLoaded = false;
                        historyController.update();
                        Future.wait<void>([
                          global.splashController.getCurrentUserData(),
                          historyController.getCallHistory(
                              global.currentUserId!, false)
                        ]);
                      } else if (index == 3) {
                        historyController.chatHistoryList = [];
                        historyController.chatHistoryList.clear();
                        historyController.chatAllDataLoaded = false;
                        historyController.update();
                        await historyController.getChatHistory(
                            global.currentUserId!, false);
                        if (historyController.chatHistoryList.isNotEmpty) {
                        } else {
                          Get.bottomSheet(
                            RecommendedAstrologerWidget(astrologerList: []),
                          );
                        }
                      } else if (index == 4) {
                        historyController.AichatHistoryList = [];
                        historyController.AichatHistoryList.clear();
                        historyController.aiChatAllDataLoaded = false;
                        historyController.update();
                        await historyController.getAiChatHistory(
                            global.currentUserId!, false);
                      } else if (index == 5) {
                        historyController.astroMallHistoryList = [];
                        historyController.astroMallHistoryList.clear();
                        historyController.isAllDataLoaded = false;
                        historyController.update();
                        await historyController.getAstroMall(
                            global.currentUserId!, false);
                        historyController.update();
                      } else if (index == 6) {
                        historyController.reportHistoryList = [];
                        historyController.reportHistoryList.clear();
                        historyController.reportAllDataLoaded = false;
                        historyController.update();
                        await historyController.getReportHistory(
                            global.currentUserId!, false);
                        historyController.update();
                      }
                    },
                    tabs: [
                      Tab(text: tr('Wallet')),
                      Tab(text: tr('Puja Booking')),
                      Tab(text: tr('Call')),
                      Tab(text: tr('Chat')),
                      Tab(text: tr('AI Chat')),
                      Tab(text: tr('Shopping')),
                      Tab(text: tr('Report')),
                    ],
                  ),
                );
              }),
              Container(
                height: Get.height * 0.9,
                child: SingleChildScrollView(
                  child: GetBuilder<CallController>(builder: (callController) {
                    return Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                      child: callController.tabController!.index == 0
                          ? const WalletHistoryWidget()
                          : callController.tabController?.index == 1
                              ? PujaBookingHistoryWidget(
                                  scrollController: callScrollController)
                              : callController.tabController?.index == 2
                                  ? CallHistoryWidget(
                                      scrollController: callScrollController)
                                  : callController.tabController?.index == 3
                                      ? const ChatHistoryWidget()
                                      : callController.tabController?.index == 4
                                          ? const AiChatHistoryWidget()
                                          : callController.tabController?.index == 5
                                              ? const ShoppingHistoryWidget()
                                              : callController
                                                          .tabController?.index ==
                                                      6
                                                  ? const ReportHistoryWidget()
                                                  : const SizedBox(),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
