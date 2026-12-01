import 'package:astrodev_guru_customer/controllers/kundliController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/widget/createKundliTitleWidget.dart';
import 'package:astrodev_guru_customer/widget/kundliBrithdateWidget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../widget/kudliBirthTimeWidget.dart';
import '../../widget/kudliBornPlaceWidget.dart';
import '../../widget/kundliGenderWidget.dart';
import '../../widget/kundliNameWidget.dart';

class CreateNewKundki extends StatelessWidget {
  CreateNewKundki({Key? key}) : super(key: key);
  final KundliController kundliController = Get.find<KundliController>();
  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
        child: Scaffold(
      appBar: AppBar(
        title: Text("Create Kundli").tr(),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 0.5,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: Get.height,
        padding: const EdgeInsets.all(13),
        child: SingleChildScrollView(
          child: GetBuilder<KundliController>(builder: (c) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: 5,
                    physics: const NeverScrollableScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: kundliController.listIcon[index].isSelected
                            ? CircleAvatar(
                                radius: 13,
                                backgroundColor: isDark
                                    ? primarylightColor
                                    : Get.theme.primaryColor,
                                child: Icon(
                                  kundliController
                                      .listIcon[kundliController.initialIndex]
                                      .icon,
                                  size: 15,
                                  color: isDark ? Colors.black : Colors.white,
                                ),
                              )
                            : kundliController.initialIndex >= index
                                ? GestureDetector(
                                    onTap: () {
                                      kundliController
                                          .backStepForCreateKundli(index);
                                      kundliController.updateIcon(
                                          kundliController.initialIndex);
                                    },
                                    child: CircleAvatar(
                                      radius: 10,
                                      backgroundColor: isDark
                                          ? primarylightColor
                                          : Get.theme.primaryColor,
                                    ),
                                  )
                                : const CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.grey,
                                  ),
                      );
                    },
                  ),
                ),
                CreateKundliTitleWidget(
                  title: kundliController.initialIndex == 0
                      ? kundliController.kundliTitle[0]
                      : kundliController.initialIndex == 1
                          ? kundliController.kundliTitle[1]
                          : kundliController.initialIndex == 2
                              ? kundliController.kundliTitle[2]
                              : kundliController.initialIndex == 3
                                  ? kundliController.kundliTitle[3]
                                  : kundliController.kundliTitle[4],
                ),
                const SizedBox(
                  height: 10,
                ),
                if (kundliController.initialIndex == 0)
                  KundliNameWidget(
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[a-zA-Z ]'))
                    ],
                    kundliController: kundliController,
                    onPressed: () {
                      if (!kundliController.isDisable) {
                        kundliController.updateInitialIndex();
                        kundliController
                            .updateIcon(kundliController.initialIndex);
                      }
                    },
                  ),
                if (kundliController.initialIndex == 1)
                  KundliGenderWidget(
                    kundliController: kundliController,
                  ),
                if (kundliController.initialIndex == 2)
                  KundliBirthDateWidget(
                    kundliController: kundliController,
                    onPressed: () {
                      kundliController.updateInitialIndex();
                      kundliController
                          .updateIcon(kundliController.initialIndex);
                    },
                  ),
                if (kundliController.initialIndex == 3)
                  KundliBirthTimeWidget(
                    kundliController: kundliController,
                    onPressed: () {
                      kundliController.updateInitialIndex();
                      kundliController
                          .updateIcon(kundliController.initialIndex);
                    },
                  ),
                if (kundliController.initialIndex == 4)
                  KundliBornPlaceWidget(
                    kundliController: kundliController,
                  )
              ],
            );
          }),
        ),
      ),
    ));
  }
}
