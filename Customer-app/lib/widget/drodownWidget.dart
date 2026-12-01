// ignore_for_file: must_be_immutable

import 'package:astrodev_guru_customer/controllers/dropDownController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DropDownWidget extends StatelessWidget {
  final List<String> item;
  final String? hint;
  final callId;
  DropDownWidget({Key? key, required this.item, this.hint, this.callId})
      : super(key: key);
  DropDownController dropDownController = Get.find<DropDownController>();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GetBuilder<DropDownController>(builder: (c) {
      String? initialVal = dropDownController.innitialValue(callId, item);
      String? validValue = item.contains(initialVal) ? initialVal : null;
      return DropdownButton(
          dropdownColor: isDark ? darkCardColor : Colors.white,
          isExpanded: true,
          underline: Container(
            height: 1,
            color: isDark ? primarylightColor : Get.theme.primaryColor,
          ),
          alignment: Alignment.bottomLeft,
          value: validValue,
          hint: Text(
            hint ?? 'hint',
          ),
          items: item.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
                value: value,
                child: Center(
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      value,
                      style: Get.theme.primaryTextTheme.bodyLarge,
                      textAlign: TextAlign.start,
                    ),
                  ),
                ));
          }).toList(),
          onChanged: (value) {
            if (callId == 1) {
              dropDownController.maritalStatusChoose(value!);
            }
            if (callId == 2) {
              dropDownController.languagetChoose(value!);
            }
            if (callId == 3) {
              dropDownController.topicChoose(value!);
            }
            if (callId == 4) {
              dropDownController.kundaliLanguage(value!);
            }
          });
    });
  }
}
