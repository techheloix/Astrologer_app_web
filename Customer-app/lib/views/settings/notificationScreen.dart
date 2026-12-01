import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';
import 'package:astrodev_guru_customer/controllers/settings_controller.dart';
import 'package:astrodev_guru_customer/utils/date_converter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../controllers/astrologer_assistant_controller.dart';
import '../../controllers/customer_support_controller.dart';
import '../../controllers/reviewController.dart';
import '../../utils/AppColors.dart';
import '../bottomNavigationBarScreen.dart';
import '../call/oneToOneVideo/onetooneVideo.dart';
import '../call/onetooneAudio/incoming_call_request.dart';
import '../chat/incoming_chat_request.dart';
import '../customer_support/customerSupportChatScreen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  SettingsController settingsController = Get.find<SettingsController>();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(
              height: 1,
              thickness: 0.5,
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
            ),
          ),
          title: Text('Notifications').tr(),
          actions: [
            GetBuilder<SettingsController>(builder: (settingsController) {
              return settingsController.notification.isEmpty
                  ? const SizedBox()
                  : IconButton(
                      onPressed: () {
                        Get.dialog(
                          AlertDialog(
                            backgroundColor:
                                isDark ? darkCardColor : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            titlePadding: const EdgeInsets.only(
                                top: 20, left: 20, right: 20),
                            contentPadding: const EdgeInsets.only(
                                top: 10, left: 20, right: 20, bottom: 20),
                            title: Column(
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  color: Colors.redAccent,
                                  size: 45,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "Delete All Notifications?",
                                  textAlign: TextAlign.center,
                                  style: Get.textTheme.titleMedium!.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18.sp,
                                    color: isDark ? Colors.white : Colors.black,
                                  ),
                                ).tr(),
                              ],
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Are you sure you want to delete all notifications?',
                                  textAlign: TextAlign.center,
                                  style: Get.textTheme.bodyMedium!.copyWith(
                                    color: isDark
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade600,
                                    fontSize: 14.sp,
                                  ),
                                ).tr(),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: 40,
                                        child: OutlinedButton(
                                          onPressed: () {
                                            Get.back();
                                          },
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: isDark
                                                ? Colors.white70
                                                : Colors.black87,
                                            side: BorderSide(
                                              color: isDark
                                                  ? Colors.grey.shade700
                                                  : Colors.grey.shade300,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30.w),
                                            ),
                                          ),
                                          child: const Text('CANCEL').tr(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: SizedBox(
                                        height: 40,
                                        child: ElevatedButton(
                                          onPressed: () {
                                            global
                                                .showOnlyLoaderDialog(context);
                                            settingsController
                                                .deleteAllNotifications();
                                            global.hideLoader();
                                            Get.back();
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.redAccent,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30.w),
                                            ),
                                          ),
                                          child: const Text('OK').tr(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.delete,
                        color: Colors.white,
                        size: 18,
                      ));
            })
          ]),
      body: GetBuilder<SettingsController>(builder: (settingsController) {
        return settingsController.notification.isEmpty
            ? Center(
                child: Text('No Notifications Available').tr(),
              )
            : ListView.builder(
                itemCount: settingsController.notification.length,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () async {
                      await FlutterCallkitIncoming.endAllCalls();
                      if (settingsController
                              .notification[index].notificationType ==
                          1) {
                        settingsController.notification[index].callStatus
                                        .toString() ==
                                    "Accepted" &&
                                settingsController.notification[index].callType
                                        .toString() !=
                                    "null"
                            ? (settingsController.notification[index].callType
                                        .toString() ==
                                    "11"
                                ? Get.to(() => OneToOneLiveScreen(
                                      channelname: settingsController
                                          .notification[index].channelName
                                          .toString(),
                                      callId: settingsController
                                              .notification[index].callId ??
                                          0,
                                      fcmToken: settingsController
                                          .notification[index].token
                                          .toString(),
                                      end_time: settingsController
                                          .notification[index].callDuration
                                          .toString(),
                                    ))
                                : Get.to(() => IncomingCallRequest(
                                      astrologerId: settingsController
                                              .notification[index]
                                              .astrologerId ??
                                          0,
                                      astrologerName: settingsController
                                                  .notification[index]
                                                  .astrologerName ==
                                              null
                                          ? "Astrologer"
                                          : settingsController
                                              .notification[index]
                                              .astrologerName,
                                      astrologerProfile: settingsController
                                                  .notification[index]
                                                  .astroProfileImage ==
                                              null
                                          ? ""
                                          : settingsController
                                              .notification[index]
                                              .astroProfileImage,
                                      token: settingsController
                                          .notification[index].token
                                          .toString(),
                                      channel: settingsController
                                          .notification[index].channelName
                                          .toString(),
                                      callId: settingsController
                                              .notification[index].callId ??
                                          0,
                                      fcmToken: settingsController
                                              .notification[index].fcmToken ??
                                          "",
                                      duration: settingsController
                                          .notification[index].callDuration
                                          .toString(),
                                      callMethod: settingsController
                                          .notification[index].callDuration
                                          .toString(),
                                    )))
                            : global.showToast(
                                message: 'You have talked to Astrologer',
                                textColor: global.textColor,
                                bgColor: global.toastBackGoundColor,
                              );
                      } else if (settingsController
                              .notification[index].notificationType ==
                          3) {
                        settingsController.notification[index].chatStatus
                                    .toString() ==
                                "Accepted"
                            ? Get.to(() => IncomingChatRequest(
                                onesignalsubscriptionid: settingsController
                                    .notification[index].subscriptionid
                                    .toString(),
                                astrologerName:
                                    settingsController.notification[index].astrologerName == null
                                        ? "Astrologer"
                                        : settingsController
                                            .notification[index].astrologerName,
                                profile: settingsController.notification[index].astroProfileImage == null
                                    ? ""
                                    : settingsController
                                        .notification[index].astroProfileImage,
                                fireBasechatId: settingsController
                                    .notification[index].firebaseChatId
                                    .toString(),
                                chatId: int.parse(settingsController.notification[index].chatId.toString()),
                                astrologerId: settingsController.notification[index].astrologerId ?? 0,
                                fcmToken: settingsController.notification[index].fcmToken.toString(),
                                duration: settingsController.notification[index].chatDuration.toString()))
                            : global.showToast(
                                message: 'You have talked to Astrologer',
                                textColor: global.textColor,
                                bgColor: global.toastBackGoundColor,
                              );
                      } else if (settingsController
                              .notification[index].notificationType ==
                          4) {
                        print('live astrologer');
                        Get.find<ReviewController>().getReviewData(
                            settingsController
                                    .notification[index].astrologerId ??
                                0);
                        await Get.find<BottomNavigationController>()
                            .getAstrologerbyId(settingsController
                                    .notification[index].astrologerId ??
                                0);
                        Get.to(() => BottomNavigationBarScreen(index: 2));
                      } else if (settingsController.notification[index].title ==
                          "Receive Message") {
                        print('Support message');
                        CustomerSupportController customerSupportController =
                            Get.find<CustomerSupportController>();
                        AstrologerAssistantController
                            astrologerAssistantController =
                            Get.find<AstrologerAssistantController>();
                        await customerSupportController.getCustomerTickets();
                        astrologerAssistantController
                            .getChatWithAstrologerAssisteant();
                        Get.to(() => CustomerSupportChat());
                      } else {
                        print('other notification');
                      }
                    },
                    child: Card(
                      color: isDark ? darkCardColor : lightCardColor,
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 10),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 83.w,
                                        child: Text(
                                          settingsController
                                              .notification[index].title!,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: Get.textTheme.bodyLarge!
                                              .copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13,
                                                  color: settingsController
                                                                  .notification[
                                                                      index]
                                                                  .callStatus
                                                                  .toString() ==
                                                              "Accepted" ||
                                                          settingsController
                                                                  .notification[
                                                                      index]
                                                                  .chatStatus
                                                                  .toString() ==
                                                              "Accepted"
                                                      ? (isDark
                                                          ? Colors.white
                                                          : Colors.black)
                                                      : (isDark
                                                          ? Colors.white70
                                                          : Colors.black54)),
                                        ).tr(),
                                      ),
                                    ],
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Get.dialog(
                                        AlertDialog(
                                          backgroundColor: isDark
                                              ? darkCardColor
                                              : Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                          titlePadding: const EdgeInsets.only(
                                              top: 20, left: 20, right: 20),
                                          contentPadding: const EdgeInsets.only(
                                              top: 10,
                                              left: 20,
                                              right: 20,
                                              bottom: 20),
                                          title: Column(
                                            children: [
                                              const Icon(
                                                Icons.warning_amber_rounded,
                                                color: Colors.redAccent,
                                                size: 45,
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                "Delete Notification?",
                                                textAlign: TextAlign.center,
                                                style: Get
                                                    .textTheme.titleMedium!
                                                    .copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18.sp,
                                                  color: isDark
                                                      ? Colors.white
                                                      : Colors.black,
                                                ),
                                              ).tr(),
                                            ],
                                          ),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'Are you sure you want to delete  notifications?',
                                                textAlign: TextAlign.center,
                                                style: Get.textTheme.bodyMedium!
                                                    .copyWith(
                                                  color: isDark
                                                      ? Colors.grey.shade400
                                                      : Colors.grey.shade600,
                                                  fontSize: 14.sp,
                                                ),
                                              ).tr(),
                                              const SizedBox(height: 24),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: SizedBox(
                                                      height: 40,
                                                      child: OutlinedButton(
                                                        onPressed: () {
                                                          Get.back();
                                                        },
                                                        style: OutlinedButton
                                                            .styleFrom(
                                                          foregroundColor:
                                                              isDark
                                                                  ? Colors
                                                                      .white70
                                                                  : Colors
                                                                      .black87,
                                                          side: BorderSide(
                                                            color: isDark
                                                                ? Colors.grey
                                                                    .shade700
                                                                : Colors.grey
                                                                    .shade300,
                                                          ),
                                                          shape:
                                                              RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        30.w),
                                                          ),
                                                        ),
                                                        child:
                                                            const Text('CANCEL')
                                                                .tr(),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: SizedBox(
                                                      height: 40,
                                                      child: ElevatedButton(
                                                        onPressed: () {
                                                          global
                                                              .showOnlyLoaderDialog(
                                                                  context);
                                                          settingsController
                                                              .deleteNotifications(
                                                                  settingsController
                                                                      .notification[
                                                                          index]
                                                                      .id!);
                                                          global.hideLoader();
                                                          Get.back();
                                                        },
                                                        style: ElevatedButton
                                                            .styleFrom(
                                                          backgroundColor:
                                                              Colors.redAccent,
                                                          foregroundColor:
                                                              Colors.white,
                                                          shape:
                                                              RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        30.w),
                                                          ),
                                                        ),
                                                        child: const Text('OK')
                                                            .tr(),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                    child: Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                      size: 18,
                                    ),
                                  )
                                ],
                              ),
                              Container(
                                width: 83.w,
                                child: Text(
                                  settingsController
                                      .notification[index].description!,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: Get.textTheme.bodySmall!.copyWith(
                                      color: settingsController
                                                      .notification[index]
                                                      .callStatus
                                                      .toString() ==
                                                  "Accepted" ||
                                              settingsController
                                                      .notification[index]
                                                      .chatStatus
                                                      .toString() ==
                                                  "Accepted"
                                          ? Colors.black
                                          : Colors.grey),
                                ).tr(),
                              ),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                        '${settingsController.notification[index].createdAt!.toString().split(" ").last.toString().split(".")[0]}',
                                        style: Get.textTheme.bodySmall!
                                            .copyWith(
                                                fontSize: 10,
                                                color: Colors.grey)),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    Text(
                                        DateConverter.dateTimeStringToDateOnly(
                                            '${settingsController.notification[index].updatedAt!}'),
                                        style: Get.textTheme.bodySmall!
                                            .copyWith(
                                                fontSize: 10,
                                                color: Colors.grey)),
                                  ],
                                ),
                              )
                            ]),
                      ),
                    ),
                  );
                });
      }),
    );
  }
}
