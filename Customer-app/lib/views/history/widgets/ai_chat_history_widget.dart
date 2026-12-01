// ignore_for_file: deprecated_member_use

import 'package:astrodev_guru_customer/controllers/history_controller.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/chatwithAI/aiChatHistoryDetailScreen.dart';
import 'package:astrodev_guru_customer/views/fakeskelton.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

class AiChatHistoryWidget extends StatefulWidget {
  const AiChatHistoryWidget({Key? key}) : super(key: key);

  @override
  State<AiChatHistoryWidget> createState() => _AiChatHistoryWidgetState();
}

class _AiChatHistoryWidgetState extends State<AiChatHistoryWidget> {
  final ScrollController aiChatScrollController = ScrollController();

  @override
  void dispose() {
    aiChatScrollController.dispose();
    super.dispose();
  }

  String _formatDuration(String? seconds) {
    final int? totalSeconds = int.tryParse(seconds ?? '');
    if (totalSeconds == null) return '0 min';
    final int minutes = totalSeconds ~/ 60;
    final int remainingSeconds = totalSeconds % 60;
    return '$minutes min $remainingSeconds sec';
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GetBuilder<HistoryController>(
      builder: (historyController) {
        return Column(children: [
          historyController.AichatHistoryList.isNotEmpty
              ? Container(
                  height: Get.height - 197,
                  child: RefreshIndicator(
                    onRefresh: () async {
                      historyController.AichatHistoryList = [];
                      historyController.AichatHistoryList.clear();
                      historyController.aiChatAllDataLoaded = false;
                      historyController.update();
                      await historyController.getAiChatHistory(
                          global.currentUserId!, false);
                    },
                    child: ListView.builder(
                      controller: aiChatScrollController,
                      itemCount: historyController.AichatHistoryList.length,
                      itemBuilder: (context, index) {
                        final item = historyController.AichatHistoryList[index];
                        return GestureDetector(
                          onTap: () {
                            if (item.id == null) return;
                            Get.to(() => AiChatHistoryDetailScreen(
                                  historyId: item.id!,
                                  fallbackAstrologerName:
                                      item.astrologerName ?? 'AI Astrologer',
                                  fallbackAstrologerImage: item.image,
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
                                      color: isDark
                                          ? darkBorderColor
                                          : primarylightColor),
                                  borderRadius: BorderRadius.circular(4.w),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 50.w,
                                            child: Text(item.createdAt == null
                                                ? ''
                                                : '${global.formatter.format(item.createdAt!)}'),
                                          ),
                                          Container(
                                            width: 50.w,
                                            child: Text(
                                              item.isFree == true
                                                  ? 'Free'
                                                  : 'Paid',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: item.isFree == true
                                                    ? Colors.green
                                                    : Colors.orange,
                                              ),
                                            ).tr(),
                                          ),
                                          Container(
                                            width: 50.w,
                                            child: Text(
                                              '${tr('Duration')}: ${_formatDuration(item.chatDuration)}',
                                              style: Get.textTheme.bodyLarge!
                                                  .copyWith(
                                                color: Colors.grey,
                                                fontSize: 12,
                                              ),
                                            ).tr(),
                                          ),
                                          if (item.isFree != true)
                                            Container(
                                              width: 50.w,
                                              child: global.getSystemFlagValueForLogin(
                                                          global
                                                              .systemFlagNameList
                                                              .walletType) ==
                                                      "Wallet"
                                                  ? Text(
                                                      '${tr('Deduction')}: ${global.getSystemFlagValueForLogin(global.systemFlagNameList.currency)} ${item.deduction ?? item.chatCharge ?? '0'}',
                                                      style: Get.textTheme
                                                          .bodyLarge!
                                                          .copyWith(
                                                        color: Colors.grey,
                                                        fontSize: 12,
                                                      ),
                                                    ).tr()
                                                  : Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          '${tr('Deduction')}: ${item.deduction ?? item.chatCharge ?? '0'}',
                                                          style: Get.textTheme
                                                              .bodyLarge!
                                                              .copyWith(
                                                            color:
                                                                Colors.grey,
                                                            fontSize: 12,
                                                          ),
                                                        ).tr(),
                                                        SizedBox(width: 0.6.w),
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
                                            ),
                                        ],
                                      ),
                                      SizedBox(
                                        width: 30.w,
                                        child: Column(children: [
                                          Text(
                                            item.astrologerName ??
                                                'AI Astrologer',
                                            style: Get.textTheme.bodyLarge!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w600,
                                                    fontSize: 15.sp),
                                            textAlign: TextAlign.center,
                                          ).tr(),
                                          SizedBox(height: 12),
                                          Container(
                                            height: 65,
                                            width: 65,
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(2.w),
                                                border: Border.all(
                                                    color: Get.theme
                                                        .primaryColor)),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(2.w),
                                              child: CachedNetworkImage(
                                                fit: BoxFit.cover,
                                                imageUrl: global.buildImageUrl(
                                                    '${item.image}'),
                                                placeholder: (context, url) =>
                                                    const Center(
                                                        child:
                                                            CircularProgressIndicator()),
                                                errorWidget:
                                                    (context, url, error) =>
                                                        Image.asset(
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
                                  ),
                                ),
                              ),
                              historyController.aiChatMoreDataAvailable ==
                                          true &&
                                      !historyController.aiChatAllDataLoaded &&
                                      historyController.AichatHistoryList
                                              .length -
                                          1 ==
                                          index
                                  ? const CircularProgressIndicator()
                                  : const SizedBox(),
                              index ==
                                      historyController.AichatHistoryList
                                              .length -
                                          1
                                  ? const SizedBox(height: 50)
                                  : const SizedBox()
                            ],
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
                      child: Text('No AI Chat History'),
                    ))
        ]);
      },
    );
  }
}
