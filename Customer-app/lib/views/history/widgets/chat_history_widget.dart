// ignore_for_file: deprecated_member_use

import 'dart:developer';
import 'package:astrodev_guru_customer/controllers/chatController.dart';
import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/chat/AcceptChatScreen.dart';
import 'package:astrodev_guru_customer/views/fakeskelton.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

class ChatHistoryWidget extends StatefulWidget {
  const ChatHistoryWidget({Key? key}) : super(key: key);

  @override
  State<ChatHistoryWidget> createState() => _ChatHistoryWidgetState();
}

class _ChatHistoryWidgetState extends State<ChatHistoryWidget> {
  final ScrollController chatScrollController = ScrollController();

  @override
  void dispose() {
    chatScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GetBuilder<HistoryController>(
      builder: (historyController) {
        return Column(children: [
          historyController.chatHistoryList.isNotEmpty
              ? Container(
                  height: Get.height - 197,
                  child: RefreshIndicator(
                    onRefresh: () async {
                      log('fkskfs');
                      historyController.chatHistoryList = [];
                      historyController.chatHistoryList.clear();
                      historyController.chatAllDataLoaded = false;
                      historyController.update();
                      await historyController.getChatHistory(global.currentUserId!, false);
                    },
                    child: ListView.builder(
                      controller: chatScrollController,
                      itemCount: historyController.chatHistoryList.length,
                      itemBuilder: (context, index) {
                        return Skeletonizer(
                          enabled: historyController.isloading,
                          child: GestureDetector(
                            onTap: () async {
                              ChatController chatController = Get.find<ChatController>();
                              global.showOnlyLoaderDialog(context);
                              await chatController.getuserReview(historyController.chatHistoryList[index].astrologerId!);
                              global.hideLoader();
                              Get.to(() => AcceptChatScreen(
                                    flagId: 0,
                                    profileImage: historyController.chatHistoryList[index].profileImage!,
                                    astrologerName: historyController.chatHistoryList[index].astrologerName!,
                                    fireBasechatId: historyController.chatHistoryList[index].chatId!,
                                    astrologerId: historyController.chatHistoryList[index].astrologerId!,
                                    chatId: historyController.chatHistoryList[index].id!,
                                    duration: (int.parse(historyController.chatHistoryList[index].totalMin.toString()) * 60).toString(),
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
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Container(width: 50.w, child: Text('${global.formatter.format(historyController.chatHistoryList[index].createdAt!)}')),
                                                Container(
                                                  width: 50.w,
                                                  child: Text(
                                                    historyController.chatHistoryList[index].chatStatus!,
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        color: historyController.chatHistoryList[index].chatStatus == "rejected" || historyController.chatHistoryList[index].chatStatus == "Rejected"
                                                            ? Colors.red
                                                            : historyController.chatHistoryList[index].chatStatus == "pending" || historyController.chatHistoryList[index].chatStatus == "Pending"
                                                                ? Colors.yellow
                                                                : Colors.green),
                                                  ).tr(),
                                                ),
                                                Container(
                                                  width: 30.w,
                                                  child: global.getSystemFlagValueForLogin(global.systemFlagNameList.walletType) == "Wallet"
                                                      ? Text(
                                                          '${tr('Rate')}: ${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${historyController.chatHistoryList[index].chatRate == null ? '0' : historyController.chatHistoryList[index].chatRate == "" ? "0" : historyController.chatHistoryList[index].chatRate}/min',
                                                          style: Get.textTheme.bodyLarge!.copyWith(
                                                            color: Colors.grey,
                                                            fontSize: 12,
                                                          ),
                                                        ).tr()
                                                      : Row(
                                                          mainAxisAlignment: MainAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              '${tr('Rate')}: ${historyController.chatHistoryList[index].chatRate == null ? '0' : historyController.chatHistoryList[index].chatRate == "" ? "0" : historyController.chatHistoryList[index].chatRate}',
                                                              style: Get.textTheme.bodyLarge!.copyWith(
                                                                color: Colors.grey,
                                                                fontSize: 12,
                                                              ),
                                                            ).tr(),
                                                            SizedBox(
                                                              width: 0.6.w,
                                                            ),
                                                            Image.network(
                                                              global.getSystemFlagValueForLogin(global.systemFlagNameList.coinIcon),
                                                              height: 1.6.h,
                                                              errorBuilder: (context, error, stackTrace) =>
                                                                  Image.asset(
                                                                'assets/images/coin.png',
                                                                height: 1.6.h,
                                                              ),
                                                            ),
                                                            Text(
                                                              "/min",
                                                              style: Get.textTheme.bodyLarge!.copyWith(
                                                                color: Colors.grey,
                                                                fontSize: 12,
                                                              ),
                                                            )
                                                          ],
                                                        ),
                                                ),
                                                Container(
                                                  width: 50.w,
                                                  child: Text(
                                                    '${tr('Duration')}: ${historyController.chatHistoryList[index].totalMin == null ? '0' : historyController.chatHistoryList[index].totalMin == "" ? "0" : historyController.chatHistoryList[index].totalMin}min',
                                                    style: Get.textTheme.bodyLarge!.copyWith(
                                                      color: Colors.grey,
                                                      fontSize: 12,
                                                    ),
                                                  ).tr(),
                                                ),
                                                Container(
                                                  width: 50.w,
                                                  child: global.getSystemFlagValueForLogin(global.systemFlagNameList.walletType) == "Wallet"
                                                      ? Text(
                                                          '${tr('Deduction')}: ${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${historyController.chatHistoryList[index].deduction}',
                                                          style: Get.textTheme.bodyLarge!.copyWith(
                                                            color: Colors.grey,
                                                            fontSize: 12,
                                                          ),
                                                        ).tr()
                                                      : Row(
                                                          mainAxisAlignment: MainAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              '${tr('Deduction')}:${historyController.chatHistoryList[index].deduction.toString().split(".").first}',
                                                              style: Get.textTheme.bodyLarge!.copyWith(
                                                                color: Colors.grey,
                                                                fontSize: 12,
                                                              ),
                                                            ).tr(),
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
                                                            ),
                                                          ],
                                                        ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              width: 30.w,
                                              child: Column(children: [
                                                Text(
                                                  historyController.chatHistoryList[index].astrologerName!,
                                                  style: Get.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600, fontSize: 15.sp),
                                                  textAlign: TextAlign.center,
                                                ).tr(),
                                                SizedBox(height: 12),
                                                Container(
                                                  height: 65,
                                                  width: 65,
                                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(2.w), border: Border.all(color: Get.theme.primaryColor)),
                                                  child: ClipRRect(
                                                    borderRadius: BorderRadius.circular(2.w),
                                                    child: CachedNetworkImage(
                                                      fit: BoxFit.cover,
                                                      imageUrl: global.buildImageUrl('${historyController.chatHistoryList[index].profileImage}'),
                                                      placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                                      errorWidget: (context, url, error) => Image.asset(
                                                        Images.deafultUser,
                                                        fit: BoxFit.cover,
                                                        height: 65,
                                                        width: 65,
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
                                historyController.chatMoreDataAvailable == true &&
                                        !historyController.chatAllDataLoaded &&
                                        historyController.chatHistoryList.length - 1 == index
                                    ? const CircularProgressIndicator()
                                    : const SizedBox(),
                                index == historyController.chatHistoryList.length - 1
                                    ? const SizedBox(
                                        height: 50,
                                      )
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
                  ? fakeSkeltonWidget()
                  : Container(
                      alignment: Alignment.center,
                      height: Get.height - 197,
                      child: Text('No Chat History'),
                    ))
        ]);
      },
    );
  }
}
