import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/customer_support/createTicketScreen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/utils/AppColors.dart';

class HelpDetailTileWidget extends StatelessWidget {
  final String text;
  final String helpSupportQuestion;
  final String helpSupportSubQuestion;
  final String subject;
  final int helpSupportQuestionId;
  final Function? ontap;
  final isChatWithUs;
  final isImage;
  const HelpDetailTileWidget({
    Key? key,
    required this.text,
    this.ontap,
    required this.subject,
    required this.isChatWithUs,
    required this.helpSupportQuestionId,
    required this.isImage,
    required this.helpSupportQuestion,
    required this.helpSupportSubQuestion,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$subject',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ).tr(),
          FutureBuilder(
            future: global.showHtml(
              html: text,
            ),
            builder: (context, snapshot) {
              return snapshot.data ?? const SizedBox();
            },
          ),
          const SizedBox(
            height: 10,
          ),
          isImage
              ? GestureDetector(
                  onTap: () {
                    print('show an image');
                    Get.dialog(AlertDialog(
                      backgroundColor: isDark ? darkCardColor : Colors.white,
                      contentPadding: const EdgeInsets.all(0),
                      titlePadding: const EdgeInsets.all(0),
                      title: SizedBox(
                        height: Get.height * 0.8,
                        width: Get.width * 0.7,
                        child: Image.asset(
                          Images.yearlyImage,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ));
                  },
                  child: SizedBox(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('See image here',
                                style: TextStyle(
                                    decoration: TextDecoration.underline,
                                    fontSize: 13,
                                    color: Colors.blue))
                            .tr(),
                        SizedBox(
                          width: 10,
                        ),
                        Icon(
                          Icons.photo,
                          size: 15,
                          color: isDark ? Colors.white70 : Colors.black87,
                        )
                      ],
                    ),
                  ),
                )
              : const SizedBox(),
          isChatWithUs == 1
              ? Center(
                  child: Column(
                    children: [
                      Text('Still need help?',
                          style: Get.textTheme.titleMedium!.copyWith(
                            fontSize: 10,
                            color: isDark ? Colors.white70 : Colors.black54,
                          )).tr(),
                      GestureDetector(
                        onTap: () {
                          Get.to(() => CreateTiketScreen(
                                helpSupportQuestion: helpSupportQuestion,
                                subject: subject,
                                helpSupportQuestionId: helpSupportQuestionId,
                                helpSupportSubQuestion: helpSupportSubQuestion,
                              ));
                        },
                        child: Container(
                          height: 30,
                          width: 100,
                          padding: const EdgeInsets.all(4),
                          alignment: Alignment.center,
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
                            color: isDark ? Colors.white60 : Colors.black54,
                          )).tr(),
                    ],
                  ),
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
