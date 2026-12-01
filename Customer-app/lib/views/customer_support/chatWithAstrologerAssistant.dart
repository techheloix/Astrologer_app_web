import 'package:astrodev_guru_customer/controllers/astrologer_assistant_controller.dart';
import 'package:astrodev_guru_customer/views/searchAstrologerScreen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/utils/AppColors.dart';

import '../../utils/images.dart';
import '../../widget/customBottomButton.dart';
import '../astrologerProfile/chat_with_assistant_screen.dart';

class ChatWithAstrologerAssistant extends StatelessWidget {
  final bool appbar;
  ChatWithAstrologerAssistant({super.key, this.appbar = false});

  final astrologerAssistantController =
      Get.find<AstrologerAssistantController>();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: appbar
          ? AppBar(
              title: Text(
                "Astrologer Assistant",
              ).tr(),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                ),
              ),
            )
          : null,
      body: Container(
          width: double.infinity,
          height: Get.height,
          decoration: BoxDecoration(
            color: isDark ? scaffoldDarkColor : Colors.grey.shade50,
          ),
          child: astrologerAssistantController.assistantList.isEmpty
              ? Center(
                  child: FittedBox(
                      child: Text(
                    "You have not texted any astrologer's assistant yet",
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ).tr()),
                )
              : GetBuilder<AstrologerAssistantController>(builder: (c) {
                  return ListView.builder(
                      itemCount:
                          astrologerAssistantController.assistantList.length,
                      padding: const EdgeInsets.all(8),
                      itemBuilder: (context, index) {
                        print(
                            "build image:- ${astrologerAssistantController.assistantList[index].profileImage}");
                        return GestureDetector(
                          onTap: () async {
                            global.isInAssistantScreen = true;
                            print(
                                "fcm:- ${astrologerAssistantController.assistantList[index].fcmToken}");
                            Get.to(() => ChatWithAstrologerAssistantScreen(
                                  flagId: 1,
                                  profileImage: astrologerAssistantController
                                      .assistantList[index].profileImage
                                      .toString(),
                                  astrologerName: astrologerAssistantController
                                      .assistantList[index].astrologerName!,
                                  fireBasechatId: astrologerAssistantController
                                      .assistantList[index].chatId,
                                  astrologerId: astrologerAssistantController
                                      .assistantList[index].astrologerId,
                                  chatId: 1,
                                  fcmtoken: astrologerAssistantController
                                      .assistantList[index].fcmToken
                                      .toString(),
                                ));
                          },
                          onLongPress: () async {
                            Get.dialog(AlertDialog(
                              backgroundColor:
                                  isDark ? darkCardColor : Colors.white,
                              title: Text(
                                "Are you sure you want delete chat with Astrologer Assistant?",
                                style: Get.textTheme.titleMedium!.copyWith(
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ).tr(),
                              content: Row(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Get.back();
                                      },
                                      child: Text('No').tr(),
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  Expanded(
                                    flex: 4,
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        global.showOnlyLoaderDialog(context);
                                        astrologerAssistantController
                                            .assistantDelete(
                                                astrologerAssistantController
                                                    .assistantList[index].id);
                                        global.hideLoader();
                                        Get.back();
                                      },
                                      child: Text('Yes').tr(),
                                    ),
                                  ),
                                ],
                              ),
                            ));
                          },
                          child: Card(
                            color: isDark ? darkCardColor : Colors.white,
                            elevation: isDark ? 0 : 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: isDark
                                    ? Colors.grey.shade800
                                    : Colors.transparent,
                                width: isDark ? 1 : 0,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  Container(
                                    height: 50,
                                    width: 50,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: isDark
                                              ? primarylightColor
                                              : Get.theme.primaryColor),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: CircleAvatar(
                                      radius: 25,
                                      backgroundColor: isDark
                                          ? Colors.grey.shade800
                                          : Colors.white,
                                      child: astrologerAssistantController
                                                  .assistantList[index]
                                                  .profileImage ==
                                              ""
                                          ? CircleAvatar(
                                              radius: 24,
                                              backgroundColor: isDark
                                                  ? Colors.grey.shade800
                                                  : Colors.white,
                                              child: Image.asset(
                                                Images.deafultUser,
                                                fit: BoxFit.cover,
                                                height: 50,
                                                width: 40,
                                              ),
                                            )
                                          : CachedNetworkImage(
                                              imageUrl: global.buildImageUrl(
                                                  '${astrologerAssistantController.assistantList[index].profileImage}'),
                                              imageBuilder: (context,
                                                      imageProvider) =>
                                                  CircleAvatar(
                                                      radius: 24,
                                                      backgroundColor: isDark
                                                          ? Colors.grey.shade800
                                                          : Colors.white,
                                                      child: Image.network(
                                                        fit: BoxFit.cover,
                                                        height: 50,
                                                        width: 40,
                                                        global.buildImageUrl(
                                                            astrologerAssistantController
                                                                .assistantList[
                                                                    index]
                                                                .profileImage),
                                                      )),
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
                                  const SizedBox(
                                    width: 20,
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${astrologerAssistantController.assistantList[index].astrologerName}'s Assistant",
                                        style: TextStyle(
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        astrologerAssistantController
                                                .assistantList[index]
                                                .lastMessage ??
                                            '',
                                        style: TextStyle(
                                            color: isDark
                                                ? Colors.white60
                                                : Colors.grey,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        DateFormat('dd MMM yyyy , hh:mm a')
                                            .format(
                                                astrologerAssistantController
                                                        .assistantList[index]
                                                        .lastMessageTime ??
                                                    DateTime.now()),
                                        style: TextStyle(
                                            color: isDark
                                                ? whiteColor
                                                : Colors.grey),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      });
                })),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? scaffoldDarkColor : whiteColor,
          border: Border(
            top: BorderSide(
                width: 0.5,
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
          ),
        ),
        padding: const EdgeInsets.all(10),
        child: CustomBottomButton(
          isDark: isDark,
          title: tr('Chat With Astrologer Assistant'),
          onTap: () {
            Get.to(() => SearchAstrologerScreen());
          },
        ),
      ),
    );
  }
}
