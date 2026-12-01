import 'package:astrodev_guru_customer/controllers/kundliController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_holo_date_picker/date_picker_theme.dart';
import 'package:flutter_holo_date_picker/widget/date_picker_widget.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class KundliBirthDateWidget extends StatelessWidget {
  final KundliController kundliController;
  final VoidCallback onPressed;
  KundliBirthDateWidget(
      {Key? key, required this.kundliController, required this.onPressed})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 250,
          child: DatePickerWidget(
            looping: false,
            dateFormat: "MMM/dd/yyyy",
            onChange: (dateTime, selectedIndex) {
              kundliController.getselectedDate(dateTime);
            },
            initialDate: DateTime(1996),
            firstDate: DateTime(1920),
            lastDate: DateTime.now().subtract(const Duration(days: 1)),
            pickerTheme: DateTimePickerTheme(
              backgroundColor: Colors.transparent,
              itemTextStyle: Get.theme.textTheme.titleMedium!.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            onConfirm: (dateTime, selectedIndex) {},
          ),
        ),
        const SizedBox(height: 20),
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
