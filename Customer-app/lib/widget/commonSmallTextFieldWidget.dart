import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';

class CommonSmallTextFieldWidget extends StatelessWidget {
  final String? titleText;
  final String hintText;
  final IconData preFixIcon;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool? readOnly;
  final int? maxLines;
  final void Function()? onTap;
  final void Function(String)? onFieldSubmitted;
  final List<TextInputFormatter>? inputFormatter;

  const CommonSmallTextFieldWidget({
    Key? key,
    this.titleText,
    required this.hintText,
    required this.preFixIcon,
    required this.controller,
    this.keyboardType,
    this.readOnly,
    this.maxLines,
    this.onTap,
    this.onFieldSubmitted,
    this.inputFormatter,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleText == null || titleText == ""
            ? const SizedBox(
                height: 10,
              )
            : Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Text(
                  titleText ?? "",
                  style: Get.theme.textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ).tr(),
              ),
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: SizedBox(
            height: 40,
            child: TextFormField(
              controller: controller,
              maxLines: maxLines,
              inputFormatters: inputFormatter ?? [],
              onFieldSubmitted: onFieldSubmitted,
              onTap: onTap,
              readOnly: readOnly ?? false,
              style: TextStyle(
                  fontSize: 14, color: isDark ? Colors.white : Colors.black),
              keyboardType: keyboardType ?? TextInputType.text,
              cursorColor: isDark ? Colors.white : Colors.black,
              decoration: InputDecoration(
                fillColor: isDark ? darkCardColor : Colors.white,
                filled: true,
                hintStyle: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white54 : Colors.black54),
                helperStyle: TextStyle(
                    color: isDark ? primarylightColor : Get.theme.primaryColor),
                contentPadding: const EdgeInsets.all(10.0),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: isDark ? darkBorderColor : Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(30.w),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.red),
                  borderRadius: BorderRadius.circular(30.w),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.red),
                  borderRadius: BorderRadius.circular(30.w),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color:
                          isDark ? primarylightColor : Get.theme.primaryColor),
                  borderRadius: BorderRadius.circular(30.w),
                ),
                hintText: tr(hintText),
                prefixIcon: Icon(
                  preFixIcon,
                  color: isDark ? Colors.white60 : Colors.grey,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
