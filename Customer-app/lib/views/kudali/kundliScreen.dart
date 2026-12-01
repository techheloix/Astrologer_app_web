import 'dart:math';

import 'package:astrodev_guru_customer/controllers/kundliController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/views/kudali/createNewKundli.dart';
import 'package:astrodev_guru_customer/views/kudali/editKundliScreen.dart';
import 'package:astrodev_guru_customer/widget/customElevatedbtn.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:responsive_sizer/responsive_sizer.dart';

// ignore: must_be_immutable
class KundaliScreen extends StatelessWidget {
  int? flag;
  KundaliScreen({super.key});

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text('Kundli').tr(),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 0.5,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              GetBuilder<KundliController>(builder: (kundliController) {
                return SizedBox(
                    height: 38,
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: TextField(
                            onChanged: (value) {
                              kundliController.searchKundli(value);
                            },
                            decoration: InputDecoration(
                                isDense: true,
                                prefixIcon: Icon(Icons.search,
                                    color: Get.theme.iconTheme.color),
                                border: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.grey),
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(25.0))),
                                enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.grey),
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(25.0))),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.grey),
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(25.0))),
                                hintText: tr('Search kundli by name'),
                                hintStyle: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11.8,
                                    fontWeight: FontWeight.w500)))));
              }),
              SizedBox(height: 8),
              GetBuilder<KundliController>(builder: (kundliController) {
                return kundliController.searchKundliList.length == 0
                    ? Column(
                        children: [
                          Container(
                              height: 500,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 10),
                              alignment: Alignment.center,
                              child: Text(
                                'Kundli not available',
                                style: TextStyle(fontSize: 18),
                              ).tr()),
                        ],
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: kundliController.searchKundliList.length,
                        separatorBuilder: (context, index) {
                          return SizedBox(height: 5);
                        },
                        itemBuilder: (context, index) {
                          return InkWell(
                            onTap: () async {
                              global.showOnlyLoaderDialog(context);
                              await kundliController.getBasicDetailChart(
                                  kundliController.searchKundliList[index].id);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3.w),
                                color: isDark ? darkCardColor : lightCardColor,
                                border: Border.all(
                                    color: isDark
                                        ? darkBorderColor
                                        : primarylightColor.withValues(
                                            alpha: 0.3),
                                    width: 0.5),
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.all(8),
                                leading: Container(
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                      color: Colors.primaries[Random()
                                          .nextInt(Colors.primaries.length)],
                                      borderRadius:
                                          BorderRadius.circular(100.w)),
                                  child: Center(
                                      child: Text(
                                          kundliController
                                              .searchKundliList[index].name[0]
                                              .toUpperCase(),
                                          style:
                                              TextStyle(color: Colors.white))),
                                ),
                                title: Text(
                                        kundliController
                                            .searchKundliList[index].name,
                                        style: Get.textTheme.titleMedium!
                                            .copyWith(
                                                fontWeight: FontWeight.w500))
                                    .tr(),
                                subtitle: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${DateFormat("dd MMM yyyy").format(kundliController.searchKundliList[index].birthDate)},${kundliController.searchKundliList[index].birthTime}',
                                      style:
                                          Get.textTheme.titleMedium!.copyWith(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      kundliController
                                          .searchKundliList[index].birthPlace,
                                      style: Get.textTheme.titleMedium!
                                          .copyWith(
                                              fontSize: 12, color: Colors.grey),
                                    ).tr(),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () async {
                                        global.showOnlyLoaderDialog(context);
                                        await kundliController
                                            .getKundliListById(index);
                                        kundliController.lat = kundliController
                                            .searchKundliList[index].latitude!;
                                        kundliController.long = kundliController
                                            .searchKundliList[index].longitude!;
                                        global.hideLoader();
                                        Get.to(() => EditKundliScreen(
                                            id: kundliController
                                                .searchKundliList[index].id!));
                                      },
                                      child: CircleAvatar(
                                        backgroundColor:
                                            Color.fromARGB(255, 235, 231, 231),
                                        radius: 12,
                                        child: Icon(Icons.edit,
                                            size: 14, color: Colors.black),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 10,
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
                                            contentPadding:
                                                const EdgeInsets.only(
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
                                                  style: Get
                                                      .textTheme.titleMedium!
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
                                                  style: Get
                                                      .textTheme.bodyMedium!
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
                                                              const Text('NO')
                                                                  .tr(),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: SizedBox(
                                                        height: 40,
                                                        child: ElevatedButton(
                                                          onPressed: () async {
                                                            global
                                                                .showOnlyLoaderDialog(
                                                                    context);
                                                            await kundliController
                                                                .deleteKundli(
                                                                    kundliController
                                                                        .searchKundliList[
                                                                            index]
                                                                        .id!);
                                                            await kundliController
                                                                .getKundliList();
                                                            Get.back();
                                                            global.hideLoader();
                                                          },
                                                          style: ElevatedButton
                                                              .styleFrom(
                                                            backgroundColor:
                                                                Colors
                                                                    .redAccent,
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
                                                          child:
                                                              const Text('YES')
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
                                      child: CircleAvatar(
                                        backgroundColor:
                                            Color.fromARGB(255, 235, 231, 231),
                                        radius: 12,
                                        child: Icon(Icons.delete,
                                            size: 14, color: Colors.red),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          );
                        });
              }),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? scaffoldDarkColor : whiteColor,
            border: Border(
              top: BorderSide(
                  width: 0.5,
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
            ),
          ),
          child: CustomElevatedButton(
            width: double.infinity,
            height: 40,
            borderRadius: 30.w,
            onPressed: () {
              KundliController kundliController = Get.find<KundliController>();
              kundliController.userName = "";
              kundliController.userNameController.clear();
              kundliController.birthKundliPlaceController.clear();
              kundliController.selectedGender = null;
              kundliController.selectedDate = null;
              kundliController.selectedTime = null;
              kundliController.isDisable = true;
              kundliController.initialIndex = 0;
              kundliController.updateIcon(0);
              kundliController.updateAllBg();
              kundliController.update();
              kundliController.pdfPrice().then((value) {
                if (value == 1) {
                  Get.to(() => CreateNewKundki());
                } else {
                  Fluttertoast.showToast(msg: "Something went wrong");
                }
              });
            },
            text: "Create New Kundli",
          )),
    );
  }
}
