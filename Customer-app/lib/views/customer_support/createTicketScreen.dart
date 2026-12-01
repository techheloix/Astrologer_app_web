import 'package:astrodev_guru_customer/controllers/customer_support_controller.dart';
import 'package:astrodev_guru_customer/views/customer_support/customerSupportChatScreen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class CreateTiketScreen extends StatelessWidget {
  final String subject;
  final String helpSupportQuestion;
  final int helpSupportQuestionId;
  final String helpSupportSubQuestion;
  CreateTiketScreen(
      {Key? key,
      required this.helpSupportQuestion,
      required this.helpSupportSubQuestion,
      required this.subject,
      required this.helpSupportQuestionId})
      : super(key: key);

  CustomerSupportController customerSupportController =
      Get.find<CustomerSupportController>();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Ticket').tr(),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 0.5,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
        ),
      ),
      body: GetBuilder<CustomerSupportController>(builder: (c) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Subject',
                  style: Get.textTheme.titleMedium!.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87),
                ).tr(),
                Text(helpSupportSubQuestion,
                    style: Get.textTheme.titleMedium!.copyWith(
                        fontSize: 15,
                        color: isDark ? Colors.white60 : Colors.grey)),
                SizedBox(
                  height: 15,
                ),
                Text(
                  'Description',
                  style: Get.textTheme.titleMedium!.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87),
                ).tr(),
                Text('Please mention your complete concern here',
                        style: Get.textTheme.titleMedium!.copyWith(
                            fontSize: 13,
                            color: isDark ? Colors.grey.shade800 : Colors.grey,
                            fontWeight: FontWeight.w300))
                    .tr(),
                const SizedBox(height: 10),
                TextField(
                  keyboardType: TextInputType.multiline,
                  minLines: 7,
                  maxLines: 7,
                  style:
                      TextStyle(color: isDark ? Colors.white : Colors.black87),
                  controller: customerSupportController.descriptionController,
                  onChanged: (val) {
                    customerSupportController.textLength = val.length;
                    customerSupportController.update();
                    print(
                        'text length : ${customerSupportController.textLength}');
                  },
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: tr("Type your concern here..."),
                    hintStyle: TextStyle(
                        color: isDark ? Colors.white30 : Colors.black38),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: isDark ? Colors.grey.shade800 : Colors.grey),
                      borderRadius: BorderRadius.all(Radius.circular(5.0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: isDark ? Colors.grey.shade800 : Colors.grey),
                      borderRadius: BorderRadius.all(Radius.circular(5.0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: isDark
                              ? primarylightColor
                              : Get.theme.primaryColor),
                      borderRadius: BorderRadius.all(Radius.circular(5.0)),
                    ),
                  ),
                ),
                SizedBox(
                  height: 15,
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Text('${customerSupportController.textLength}/50',
                        style: Get.textTheme.titleMedium!.copyWith(
                            fontSize: 10,
                            color: isDark ? Colors.white30 : Colors.grey)),
                  ),
                )
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: GetBuilder<CustomerSupportController>(builder: (c) {
        final isDisabled = customerSupportController.textLength < 50;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? scaffoldDarkColor : whiteColor,
            border: Border(
              top: BorderSide(
                  width: 0.5,
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () async {
              if (isDisabled) {
                global.showToast(
                  message: tr('Please enter more than 50 words'),
                  textColor: global.textColor,
                  bgColor: global.toastBackGoundColor,
                );
              } else {
                customerSupportController.textLength = 0;
                global.showOnlyLoaderDialog(context);
                await customerSupportController.createCustomerTickets(
                    subject,
                    helpSupportQuestionId,
                    helpSupportQuestion,
                    helpSupportSubQuestion);
                global.hideLoader();
                Get.to(() => CustomerSupportChat());
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: isDisabled
                    ? (isDark ? Colors.grey.shade800 : Colors.grey.shade300)
                    : (isDark ? primarylightColor : Get.theme.primaryColor),
              ),
              height: 45,
              alignment: Alignment.center,
              width: double.infinity,
              child: Text(
                'Chat with us',
                style: Get.theme.textTheme.titleMedium!.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                    color: isDisabled
                        ? (isDark ? Colors.white30 : Colors.grey.shade600)
                        : Colors.black),
              ).tr(),
            ),
          ),
        );
      }),
    );
  }
}
