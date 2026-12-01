import 'package:astrodev_guru_customer/controllers/advancedPanchangController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/global.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/views/panchang/panchangScreen.dart';
import 'package:astrodev_guru_customer/views/panchang/widgets/titleCardwidget.dart';
import 'package:astrodev_guru_customer/widget/horoscopeRotateWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:easy_localization/easy_localization.dart';

class PanchangOverviewWidget extends StatelessWidget {
  final PanchangController panchangController;
  PanchangOverviewWidget({super.key, required this.panchangController});

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return panchangController.vedicPanchangModel != null &&
            panchangController.vedicPanchangModel != ""
        ? Container(
            padding: EdgeInsets.fromLTRB(2.w, 5.w, 2.w, 2.w),
            decoration: BoxDecoration(
              color: isDark ? scaffoldDarkColor : lightCardColor,
            ),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Today's Panchang",
                        style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w600,
                            color: isDark ? textDarkColor : Color(0xffFF0000)),
                      ).tr(),
                      SizedBox(height: 2.w),
                      GestureDetector(
                        onTap: () async {
                          String? ipAddress =
                              await apiHelper.getPublicIPAddress();
                          panchangController.getPanchangVedic(
                            DateTime.now(),
                            ipAddress,
                          );
                          // global.hideLoader();
                          Get.to(() => PanchangScreen());
                        },
                        child: Text(
                          '${tr("View Details")} →',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isDark ? primarylightColor : Colors.black,
                            letterSpacing: -0.2,
                          ),
                        ).tr(),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),

                // 🔹 Tithi
                TitleCardWidget(
                  label: "${tr("Tithi")}",
                  name:
                      " ${panchangController.vedicPanchangModel?.recordList?.response?.tithi?.name}",
                  value:
                      "${panchangController.vedicPanchangModel?.recordList?.response?.tithi?.special}",
                  startTime:
                      "${panchangController.vedicPanchangModel?.recordList?.response?.tithi?.start}",
                  endTime:
                      "${panchangController.vedicPanchangModel?.recordList?.response?.tithi?.end}",
                  color: isDark ? Colors.tealAccent : const Color(0xFF0C72C6),
                ),

                // 🔹 Nakshatra
                TitleCardWidget(
                  label: "${tr("Nakshatra")}",
                  name:
                      "${panchangController.vedicPanchangModel?.recordList?.response?.nakshatra?.name}",
                  value:
                      "${panchangController.vedicPanchangModel?.recordList?.response?.nakshatra?.special}",
                  startTime:
                      "${panchangController.vedicPanchangModel?.recordList?.response?.nakshatra?.start}",
                  endTime:
                      "${panchangController.vedicPanchangModel?.recordList?.response?.nakshatra?.end}",
                  color: isDark
                      ? Colors.lightGreenAccent
                      : const Color(0xFF0D7B62),
                ),

                // 🔹 Rasi Section
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(1.w),
                  margin: EdgeInsets.all(1.w),
                  decoration: BoxDecoration(
                    color: isDark ? darkCardColor : lightCardColor,
                    border: Border.all(
                        color: isDark
                            ? darkBorderColor
                            : primarylightColor.withValues(alpha: 0.5),
                        width: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                          top: -35,
                          right: -30,
                          child: const HoroscopeRotateAnimation(size: 120)),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${tr("Rasi")}",
                              style: Get.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? textDarkColor
                                    : Get.theme.primaryColor,
                                fontSize: 20.sp,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              panchangController.vedicPanchangModel?.recordList
                                      ?.response?.rasi?.name ??
                                  "-",
                              style: Get.textTheme.bodyLarge?.copyWith(
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? Colors.grey.shade500
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        : const SizedBox.shrink();
  }
}
