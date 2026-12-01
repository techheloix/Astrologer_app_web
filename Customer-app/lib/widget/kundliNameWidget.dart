import 'package:astrodev_guru_customer/controllers/kundliController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

// ignore: must_be_immutable
class KundliNameWidget extends StatelessWidget {
  final KundliController kundliController;
  final VoidCallback onPressed;
  List<TextInputFormatter>? inputFormatters;
  KundliNameWidget(
      {Key? key,
      required this.kundliController,
      required this.onPressed,
      this.inputFormatters})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        TextField(
          inputFormatters: inputFormatters,
          controller: kundliController.userNameController,
          onChanged: (text) {
            kundliController.updateIsDisable();
            kundliController.getName(text);
          },
          textCapitalization: TextCapitalization.words,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 14,
          ),
          cursorColor: isDark ? Colors.white : Colors.black,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: isDark ? darkCardColor : Colors.white,
            border: OutlineInputBorder(
              borderSide: BorderSide(
                  color: isDark ? darkBorderColor : Colors.grey.shade300),
              borderRadius: const BorderRadius.all(Radius.circular(10.0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                  color: isDark ? darkBorderColor : Colors.grey.shade300),
              borderRadius: const BorderRadius.all(Radius.circular(10.0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                  color: isDark ? primarylightColor : Get.theme.primaryColor),
              borderRadius: const BorderRadius.all(Radius.circular(10.0)),
            ),
            hintText: tr('User Name'),
            hintStyle: TextStyle(
              color: isDark ? Colors.white54 : Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        SizedBox(
          width: double.infinity,
          height: 45,
          child: TextButton(
            style: ButtonStyle(
              padding: WidgetStateProperty.all(EdgeInsets.all(0)),
              backgroundColor:
                  WidgetStateProperty.all(kundliController.isDisable
                      ? Color.fromARGB(255, 209, 204, 204)
                      : isDark
                          ? primarylightColor
                          : Get.theme.primaryColor),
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
              style: Get.theme.primaryTextTheme.titleMedium!.copyWith(
                  color: kundliController.isDisable
                      ? Color.fromARGB(255, 100, 98, 98)
                      : Colors.black),
            ).tr(),
          ),
        ),
      ],
    );
  }
}
