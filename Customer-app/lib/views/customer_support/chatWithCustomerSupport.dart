import 'package:astrodev_guru_customer/controllers/customer_support_controller.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/date_converter.dart';
import 'package:astrodev_guru_customer/views/customer_support/customer_support_chat_screen.dart';
import 'package:astrodev_guru_customer/views/customer_support/helpAndSupportScreen.dart';
import 'package:astrodev_guru_customer/widget/customBottomButton.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:responsive_sizer/responsive_sizer.dart';

class ChatWithCustomerSupport extends StatelessWidget {
  const ChatWithCustomerSupport({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: Get.height,
        decoration: BoxDecoration(
            color: isDark ? scaffoldDarkColor : Colors.grey.shade50),
        child: GetBuilder<CustomerSupportController>(
            builder: (customerSupportController) {
          return customerSupportController.ticketList.isEmpty
              ? Center(
                  child: Text('No ticket available').tr(),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: ListView.builder(
                          itemCount:
                              customerSupportController.ticketList.length,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () async {
                                print(
                                    'firebase chatd :- ${customerSupportController.ticketList[index].chatId}');
                                if (customerSupportController
                                        .ticketList[index].chatId !=
                                    "") {
                                  global.showOnlyLoaderDialog(context);
                                  customerSupportController.reviewController
                                      .clear();
                                  customerSupportController.rating = 0;
                                  customerSupportController.reviewId = null;
                                  await customerSupportController
                                      .getCustomerReview(
                                          customerSupportController
                                              .ticketList[index].id!);
                                  customerSupportController.status =
                                      customerSupportController
                                          .ticketList[index].ticketStatus!;
                                  customerSupportController.isIn = true;
                                  customerSupportController.tickitIndex = index;
                                  customerSupportController.update();
                                  global.hideLoader();
                                  Get.to(() => CustomerSupportChatScreen(
                                        flagId: 1,
                                        ticketNo: customerSupportController
                                            .ticketList[index].ticketNumber!,
                                        fireBasechatId:
                                            customerSupportController
                                                .ticketList[index].chatId!,
                                        ticketId: customerSupportController
                                            .ticketList[index].id!,
                                        ticketStatus: customerSupportController
                                            .ticketList[index].ticketStatus!,
                                      ));
                                }
                              },
                              onLongPress: () {
                                print('long pressed');
                                Get.dialog(AlertDialog(
                                  backgroundColor: Colors.white,
                                  title: Text(
                                    "Are you sure you want delete ticket?",
                                    style: Get.textTheme.titleMedium,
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
                                            global
                                                .showOnlyLoaderDialog(context);
                                            await customerSupportController
                                                .deleteOneTicket(
                                              customerSupportController
                                                  .ticketList[index].id!,
                                            );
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
                              child: Container(
                                  margin: const EdgeInsets.all(6),
                                  width: Get.width,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                  ),
                                  child: Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  "${customerSupportController.ticketList[index].name}"
                                                      .toUpperCase(),
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              ),
                                              customerSupportController
                                                          .ticketList[index]
                                                          .ticketStatus!
                                                          .toUpperCase() ==
                                                      "PAUSE"
                                                  ? ElevatedButton(
                                                      onPressed: () async {
                                                        global
                                                            .showOnlyLoaderDialog(
                                                                context);
                                                        await customerSupportController
                                                            .restartSupportChat(
                                                                customerSupportController
                                                                    .ticketList[
                                                                        index]
                                                                    .id!);
                                                        global.hideLoader();
                                                      },
                                                      child:
                                                          Text('Restart Chat')
                                                              .tr())
                                                  : Text(
                                                      "${customerSupportController.ticketList[index].ticketStatus ?? 'waiting'}"
                                                          .toUpperCase(),
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: customerSupportController
                                                                    .ticketList[
                                                                        index]
                                                                    .ticketStatus!
                                                                    .toUpperCase() ==
                                                                "WAITING"
                                                            ? Colors.blue
                                                            : customerSupportController
                                                                        .ticketList[
                                                                            index]
                                                                        .ticketStatus!
                                                                        .toUpperCase() ==
                                                                    "OPEN"
                                                                ? Colors.green
                                                                : Colors.red,
                                                      ),
                                                    )
                                            ],
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text('Ticket No:${customerSupportController.ticketList[index].ticketNumber}')
                                                  .tr(),
                                              Text(
                                                  '${customerSupportController.ticketList[index].description}'),
                                              Text(DateConverter
                                                  .dateTimeStringToDateTime(
                                                      customerSupportController
                                                          .ticketList[index]
                                                          .createdAt!
                                                          .toString())),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  )),
                            );
                          }),
                    ),
                    const SizedBox(
                      height: 50,
                    )
                  ],
                );
        }),
      ),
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
        child: GetBuilder<CustomerSupportController>(
            builder: (customerSupportController) {
          return CustomBottomButton(
            isDark: isDark,
            title: tr('Chat With Customer Support'),
            onTap: () async {
              global.showOnlyLoaderDialog(context);
              await customerSupportController.getClosedTicketStatus();
              if (!customerSupportController.isOpenTicket) {
                await customerSupportController.getHelpAndSupport();
                global.hideLoader();
                Get.to(() => HeplAndSupportScreen());
              } else {
                global.hideLoader();
                Get.dialog(
                  AlertDialog(
                    backgroundColor: isDark ? darkCardColor : Colors.white,
                    title: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: isDark
                              ? primarylightColor
                              : Get.theme.primaryColor,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "You already have an open ticket",
                            style: Get.textTheme.titleMedium!.copyWith(
                              color: isDark ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                          ).tr(),
                        ),
                      ],
                    ),
                    contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 15),
                    content: Text(
                      "Please resolve or close your active ticket before opening a new support request.",
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ).tr(),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Get.back();
                        },
                        child: Text(
                          'Ok',
                          style: TextStyle(
                            color: isDark
                                ? primarylightColor
                                : Get.theme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ).tr(),
                      ),
                    ],
                  ),
                );
              }
            },
          );
        }),
      ),
    );
  }
}
