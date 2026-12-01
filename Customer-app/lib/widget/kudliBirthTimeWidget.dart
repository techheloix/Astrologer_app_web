// ignore_for_file: non_constant_identifier_names, must_be_immutable, import_of_legacy_library_into_null_safe

import 'package:astrodev_guru_customer/controllers/kundliController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_time_picker_spinner/flutter_time_picker_spinner.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class KundliBirthTimeWidget extends StatelessWidget {
  final KundliController kundliController;
  final VoidCallback? onPressed;
  KundliBirthTimeWidget(
      {Key? key, required this.kundliController, this.onPressed})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TimePickerSpinner(
          is24HourMode: true,
          normalTextStyle: TextStyle(
              fontSize: 15, color: isDark ? Colors.white54 : Colors.black54),
          highlightedTextStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black),
          onTimeChange: (date) {
            kundliController.getSelectedTime(date);
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Checkbox(
              value: kundliController.isTimeOfBirthKnow,
              activeColor: isDark ? primarylightColor : Get.theme.primaryColor,
              checkColor: isDark ? Colors.black : Colors.white,
              onChanged: (bool? value) {
                kundliController.updateCheck(value);
              },
            ),
            Text('Dont\'t know my exact time of birth',
                    style: Get.textTheme.titleMedium!.copyWith(fontSize: 12))
                .tr()
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 8.0),
          child: Text(
                  'Note:Without time of birth,we can still achive upto 80% accurate predictions',
                  style: Get.textTheme.titleMedium!.copyWith(
                      fontSize: 12,
                      color: isDark ? Colors.white70 : Colors.black54))
              .tr(),
        ),
        const SizedBox(
          height: 20,
        ),
        SizedBox(
          width: double.infinity,
          height: 45,
          child: TextButton(
            style: ButtonStyle(
              padding: WidgetStateProperty.all(const EdgeInsets.all(0)),
              backgroundColor: WidgetStateProperty.all(
                  isDark ? primarylightColor : Get.theme.primaryColor),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.w),
                ),
              ),
            ),
            onPressed: onPressed,
            child: Text(
              'Next',
              textAlign: TextAlign.center,
              style: Get.theme.primaryTextTheme.titleMedium!
                  .copyWith(color: isDark ? Colors.black : Colors.white),
            ).tr(),
          ),
        ),
      ],
    );
  }
}
