import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';

import '../views/customer_support/createTicketScreen.dart';

class CommonListTileWidget extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final String subject;
  final int helpSupportQuestionId;
  final String helpSupportQuestion;
  final String helpSupportSubQuestion;
  final int isChatWithUs;
  final bool isSubCategory;
  const CommonListTileWidget(
      {Key? key,
      required this.helpSupportQuestion,
      required this.helpSupportSubQuestion,
      required this.title,
      required this.isSubCategory,
      required this.onTap,
      required this.isChatWithUs,
      required this.subject,
      required this.helpSupportQuestionId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(6.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Get.textTheme.titleSmall!.copyWith(
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ).tr(),
                Spacer(),
                isSubCategory
                    ? Icon(
                        Icons.arrow_forward_ios,
                        color: isDark
                            ? Colors.grey.shade400
                            : Get.theme.iconTheme.color,
                        size: 14,
                      )
                    : const SizedBox()
              ],
            ),
          ),
          isChatWithUs == 1
              ? Column(
                  children: [
                    Text('Still need help?',
                            style: Get.textTheme.titleMedium!.copyWith(
                                fontSize: 10,
                                color:
                                    isDark ? Colors.white70 : Colors.black54))
                        .tr(),
                    GestureDetector(
                      onTap: () {
                        Get.to(() => CreateTiketScreen(
                              helpSupportQuestion: helpSupportQuestion,
                              subject: subject,
                              helpSupportSubQuestion: "",
                              helpSupportQuestionId: helpSupportQuestionId,
                            ));
                      },
                      child: Container(
                        height: 30,
                        width: 100,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: isDark
                              ? primarylightColor
                              : Get.theme.primaryColor,
                        ),
                        child: FittedBox(
                          child: Text(
                            'Chat with us',
                            style: Get.textTheme.titleMedium!.copyWith(
                              fontSize: 13,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ).tr(),
                        ),
                      ),
                    ),
                    Text('Wait time - 5 min',
                            style: Get.textTheme.titleMedium!.copyWith(
                                fontSize: 10,
                                color:
                                    isDark ? Colors.white60 : Colors.black54))
                        .tr(),
                  ],
                )
              : const SizedBox(),
          Divider(
            thickness: 0.5,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          )
        ],
      ),
    );
  }
}
