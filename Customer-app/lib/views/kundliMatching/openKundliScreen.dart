import 'dart:math';

import 'package:astrodev_guru_customer/controllers/kundliController.dart';
import 'package:astrodev_guru_customer/controllers/kundliMatchingController.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:responsive_sizer/responsive_sizer.dart';

class OpenKundliScreen extends StatelessWidget {
  OpenKundliScreen({Key? key}) : super(key: key);
  final KundliMatchingController kundliMatchingController =
      Get.find<KundliMatchingController>();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GetBuilder<KundliController>(builder: (kundliController) {
            return SizedBox(
              height: 45,
              child: TextFormField(
                onChanged: (value) {
                  kundliController.searchKundli(value);
                },
                style: TextStyle(
                    fontSize: 16, color: isDark ? Colors.white : Colors.black),
                keyboardType: TextInputType.text,
                cursorColor: isDark ? Colors.white : Colors.black,
                decoration: InputDecoration(
                  fillColor: isDark ? darkCardColor : Colors.white,
                  filled: true,
                  contentPadding: const EdgeInsets.all(10),
                  hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                  helperStyle: TextStyle(color: Get.theme.primaryColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(
                        color: isDark ? darkBorderColor : Colors.grey),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide(
                        color: isDark ? darkBorderColor : Colors.grey.shade400),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.red),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.red),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Get.theme.primaryColor),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  hintText: "Search Kundli by Name",
                  prefixIcon: IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.search,
                      color: isDark ? Colors.white70 : Colors.black,
                      size: 20,
                    ),
                  ),
                ),
              ),
            );
          }),
          SizedBox(height: 10),
          Divider(
            height: 5,
            thickness: 0.5,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
          SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.only(bottom: 10.0),
            child: Text(
              "Recently Opened",
              style: Theme.of(context).primaryTextTheme.titleMedium,
            ).tr(),
          ),
          Expanded(
            child: GetBuilder<KundliController>(builder: (kundliController) {
              return kundliController.searchKundliList.isEmpty
                  ? Center(
                      child: Text(kundliController.emptyScreenText),
                    )
                  : ListView.separated(
                      separatorBuilder: (BuildContext context, int index) =>
                          const Divider(),
                      itemCount: kundliController.searchKundliList.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            kundliMatchingController.openKundliData(
                                kundliController.searchKundliList, index);
                            kundliMatchingController
                                .onHomeTabBarIndexChanged(1);
                          },
                          child: ListTile(
                            leading: Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                color: Colors.primaries[
                                    Random().nextInt(Colors.primaries.length)],
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  kundliController
                                      .searchKundliList[index].name[0]
                                      .toUpperCase(),
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  kundliController.searchKundliList[index].name,
                                  style: Get.textTheme.titleMedium,
                                ),
                                Text(
                                  "${DateFormat("dd MMM yyyy").format(kundliController.searchKundliList[index].birthDate)},${kundliController.searchKundliList[index].birthTime}",
                                  style: Theme.of(context)
                                      .primaryTextTheme
                                      .titleSmall!
                                      .copyWith(
                                          fontSize: 10, color: Colors.grey),
                                ),
                                Text(
                                  kundliController
                                      .searchKundliList[index].birthPlace,
                                  style: Theme.of(context)
                                      .primaryTextTheme
                                      .titleSmall!
                                      .copyWith(
                                          fontSize: 10, color: Colors.grey),
                                ),
                              ],
                            ),
                            trailing: IconButton(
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
                                          "Delete Kundli?",
                                          textAlign: TextAlign.center,
                                          style: Get.textTheme.titleMedium!
                                              .copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18.sp,
                                          ),
                                        ).tr(),
                                      ],
                                    ),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          "Are you sure you want to permanently delete this kundli?",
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
                                                  style:
                                                      OutlinedButton.styleFrom(
                                                    foregroundColor: isDark
                                                        ? Colors.white70
                                                        : Colors.black87,
                                                    side: BorderSide(
                                                      color: isDark
                                                          ? Colors.grey.shade700
                                                          : Colors
                                                              .grey.shade300,
                                                    ),
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              30.w),
                                                    ),
                                                  ),
                                                  child: const Text('NO').tr(),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: SizedBox(
                                                height: 40,
                                                child: ElevatedButton(
                                                  onPressed: () async {
                                                    global.showOnlyLoaderDialog(
                                                        context);
                                                    await kundliController
                                                        .deleteKundli(
                                                            kundliController
                                                                .searchKundliList[
                                                                    index]
                                                                .id!);
                                                    if (kundliMatchingController
                                                            .boykundliId ==
                                                        kundliController
                                                            .searchKundliList[
                                                                index]
                                                            .id!) {
                                                      kundliMatchingController
                                                          .boykundliId = null;
                                                      kundliMatchingController
                                                          .cBoysName.text = "";
                                                      kundliMatchingController
                                                          .onBoyDateSelected(
                                                              DateTime.now());
                                                      kundliMatchingController
                                                          .cBoysBirthTime
                                                          .text = DateFormat
                                                              .jm()
                                                          .format(
                                                              DateTime.now());
                                                      kundliMatchingController
                                                              .cBoysBirthPlace
                                                              .text =
                                                          "New Delhi,Delhi,India";
                                                      kundliMatchingController
                                                          .update();
                                                    } else if (kundliMatchingController
                                                            .girlKundliId ==
                                                        kundliController
                                                            .searchKundliList[
                                                                index]
                                                            .id!) {
                                                      kundliMatchingController
                                                          .girlKundliId = null;
                                                      kundliMatchingController
                                                          .cGirlName.text = "";
                                                      kundliMatchingController
                                                          .onGirlDateSelected(
                                                              DateTime.now());
                                                      kundliMatchingController
                                                          .cGirlBirthTime
                                                          .text = DateFormat
                                                              .jm()
                                                          .format(
                                                              DateTime.now());
                                                      kundliMatchingController
                                                              .cGirlBirthPlace
                                                              .text =
                                                          "New Delhi,Delhi,India";
                                                      kundliMatchingController
                                                          .update();
                                                    }
                                                    await kundliController
                                                        .getKundliList();
                                                    Get.back();
                                                    global.hideLoader();
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.redAccent,
                                                    foregroundColor:
                                                        Colors.white,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              30.w),
                                                    ),
                                                  ),
                                                  child: const Text('YES').tr(),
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
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        );
                      },
                    );
            }),
          ),
        ],
      ),
    );
  }
}
